import Foundation
import AVFoundation
import Speech
import Combine

// MARK: - 语音识别

@MainActor
final class SpeechRecognizer: NSObject, ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var transcript = ""
    @Published private(set) var partialTranscript = ""
    @Published private(set) var errorMessage: String?
    @Published private(set) var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined

    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var currentLanguage: AppLanguage = LanguageCatalog.language(for: "en")
    private var onUpdate: ((String, Bool) -> Void)?
    private var hasFinished = false

    func requestAuthorization() async -> Bool {
        authorizationStatus = SFSpeechRecognizer.authorizationStatus()
        if authorizationStatus == .notDetermined {
            authorizationStatus = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { status in
                    continuation.resume(returning: status)
                }
            }
        }
        if !isRecordPermissionGranted {
            let granted = await requestRecordPermission()
            if !granted {
                errorMessage = "麦克风权限未开启，请在系统设置中允许访问麦克风。"
                return false
            }
        } else {
            _ = await requestRecordPermission()
        }
        guard authorizationStatus == .authorized else {
            errorMessage = "语音识别权限未开启，请在系统设置中允许语音识别。"
            return false
        }
        return true
    }

    private var isRecordPermissionGranted: Bool {
        AVAudioSession.sharedInstance().recordPermission == .granted
    }

    private func requestRecordPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func start(language: AppLanguage, onUpdate: ((String, Bool) -> Void)? = nil) async {
        guard !isRecording else { return }
        self.currentLanguage = language
        self.onUpdate = onUpdate
        self.transcript = ""
        self.partialTranscript = ""
        self.errorMessage = nil
        self.hasFinished = false

        guard await requestAuthorization() else { return }

        let locale = language.isAuto ? Locale.current.identifier : language.speechLocale
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: locale)) ?? SFSpeechRecognizer() else {
            errorMessage = "当前设备暂不支持语音识别。"
            return
        }
        guard recognizer.isAvailable else {
            errorMessage = "语音识别暂时不可用，请稍后再试。"
            return
        }
        self.recognizer = recognizer

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            if recognizer.supportsOnDeviceRecognition {
                request.requiresOnDeviceRecognition = false
            }
            recognitionRequest = request

            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
                self?.recognitionRequest?.append(buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()
            isRecording = true

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor in
                    guard let self else { return }
                    if let result {
                        let text = result.bestTranscription.formattedString
                        self.partialTranscript = text
                        self.transcript = text
                        self.onUpdate?(text, result.isFinal)
                        if result.isFinal {
                            self.finish()
                        }
                    }
                    if let error, !self.hasFinished {
                        self.hasFinished = true
                        if (error as NSError).code != 1110 { // 无语音输入属正常结束
                            self.errorMessage = "没有识别到语音，请再说一次。"
                        }
                        self.finish()
                    }
                }
            }
        } catch {
            errorMessage = "无法启动麦克风：\(error.localizedDescription)"
            finish()
        }
    }

    func stop() {
        onUpdate?(transcript, true)
        finish()
    }

    private func finish() {
        guard isRecording || audioEngine.isRunning || recognitionTask != nil else { return }
        hasFinished = true
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

// MARK: - 语音合成

@MainActor
final class SpeechSynthService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechSynthService()

    @Published private(set) var isSpeaking = false
    @Published private(set) var speakingText: String?

    private let synthesizer = AVSpeechSynthesizer()
    private var completion: (() -> Void)?

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, language: AppLanguage, speed: Double = 50, completion: (() -> Void)? = nil) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        stop()

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = Self.voice(for: language)
        let normalizedSpeed = max(0, min(100, speed)) / 50.0
        utterance.rate = min(AVSpeechUtteranceMaximumSpeechRate - 0.01,
                             max(AVSpeechUtteranceMinimumSpeechRate,
                                 AVSpeechUtteranceDefaultSpeechRate * Float(normalizedSpeed)))
        utterance.volume = 1.0
        utterance.pitchMultiplier = 1.0
        self.completion = completion

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            // 即使音频会话配置失败，也尝试播放
        }

        speakingText = trimmed
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
        speakingText = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    static func voice(for language: AppLanguage) -> AVSpeechSynthesisVoice? {
        if let exact = AVSpeechSynthesisVoice(language: language.speechLocale) {
            return exact
        }
        let languageCode = language.speechLocale.split(separator: "-").first.map(String.init) ?? "en"
        return AVSpeechSynthesisVoice(language: languageCode)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.speakingText = nil
            self.completion?()
            self.completion = nil
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.speakingText = nil
            self.completion = nil
        }
    }
}
