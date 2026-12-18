// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import AVFoundation
import Speech

final class SpeechBufferSinkLTR: @unchecked Sendable {
    private let lockLTR = NSLock()
    private var requestLTR: SFSpeechAudioBufferRecognitionRequest?

    func setRequestLTR(_ requestLTRValue: SFSpeechAudioBufferRecognitionRequest?) {
        lockLTR.lock()
        requestLTR = requestLTRValue
        lockLTR.unlock()
    }

    func appendLTR(_ bufferLTRValue: AVAudioPCMBuffer) {
        lockLTR.lock()
        let currentLTR = requestLTR
        lockLTR.unlock()
        currentLTR?.append(bufferLTRValue)
    }
}

@MainActor
final class SpeechLTRRecognizer: ObservableObject {
    @Published var transcriptLTR = ""
    @Published var isRecordingLTR = false
    @Published var isStartingLTR = false
    @Published var permissionMessageLTR: String?
    @Published var errorMessageLTR: String?

    private let audioEngineLTR = AVAudioEngine()
    private let sinkLTR = SpeechBufferSinkLTR()
    private var requestLTR: SFSpeechAudioBufferRecognitionRequest?
    private var taskLTR: SFSpeechRecognitionTask?
    private var recognizerLTR: SFSpeechRecognizer?
    private var sessionIDLTR = UUID()
    private var tapInstalledLTR = false

    func startLTR(languageCodeLTR: String) async -> Bool {
        guard !isRecordingLTR, !isStartingLTR else { return false }
        isStartingLTR = true
        defer { isStartingLTR = false }
        permissionMessageLTR = nil
        errorMessageLTR = nil
        transcriptLTR = ""

        let micGrantedLTR = await requestMicrophoneLTR()
        guard micGrantedLTR else {
            permissionMessageLTR = "需要麦克风权限才能进行语音翻译，请前往系统设置开启。"
            return false
        }
        let speechGrantedLTR = await requestSpeechLTR()
        guard speechGrantedLTR else {
            permissionMessageLTR = "需要语音识别权限才能把语音转换成文字，请前往系统设置开启。"
            return false
        }
        let localeLTR = Locale(identifier: LanguageLTRCatalog.speechLocaleLTR(languageCodeLTR))
        guard let recognizerLTRValue = SFSpeechRecognizer(locale: localeLTR), recognizerLTRValue.isAvailable else {
            errorMessageLTR = "当前语言的语音识别暂不可用"
            return false
        }
        recognizerLTR = recognizerLTRValue
        let requestLTRValue = SFSpeechAudioBufferRecognitionRequest()
        requestLTRValue.shouldReportPartialResults = true
        requestLTRValue.taskHint = .dictation
        requestLTR = requestLTRValue
        sinkLTR.setRequestLTR(requestLTRValue)

        do {
            let audioSessionLTR = AVAudioSession.sharedInstance()
            try audioSessionLTR.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSessionLTR.setActive(true, options: .notifyOthersOnDeactivation)
            let inputNodeLTR = audioEngineLTR.inputNode
            let formatLTR = inputNodeLTR.outputFormat(forBus: 0)
            inputNodeLTR.removeTap(onBus: 0)
            inputNodeLTR.installTap(onBus: 0, bufferSize: 2048, format: formatLTR) { [sinkLTR] bufferLTR, _ in
                sinkLTR.appendLTR(bufferLTR)
            }
            tapInstalledLTR = true
            audioEngineLTR.prepare()
            try audioEngineLTR.start()
        } catch {
            errorMessageLTR = "无法启动麦克风录音，请检查音频设备后重试"
            cleanupLTR()
            return false
        }

        let currentSessionLTR = UUID()
        sessionIDLTR = currentSessionLTR
        isRecordingLTR = true
        taskLTR = recognizerLTRValue.recognitionTask(with: requestLTRValue) { [weak self] resultLTR, errorLTR in
            let textLTR = resultLTR?.bestTranscription.formattedString
            let isFinalLTR = resultLTR?.isFinal ?? false
            let errorTextLTR = Self.mapRecognitionErrorLTR(errorLTR)
            Task { @MainActor in
                guard let self, self.sessionIDLTR == currentSessionLTR else { return }
                if let textLTR {
                    self.transcriptLTR = textLTR
                }
                if let errorTextLTR, self.transcriptLTR.isEmpty {
                    self.errorMessageLTR = errorTextLTR
                }
                if isFinalLTR || errorLTR != nil {
                    self.finishRecognitionLTR(sessionIDLTR: currentSessionLTR)
                }
            }
        }
        return true
    }

    func stopLTR() {
        guard isRecordingLTR else { return }
        isRecordingLTR = false
        if tapInstalledLTR {
            audioEngineLTR.inputNode.removeTap(onBus: 0)
            tapInstalledLTR = false
        }
        if audioEngineLTR.isRunning {
            audioEngineLTR.stop()
        }
        requestLTR?.endAudio()
        sinkLTR.setRequestLTR(nil)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let taskLTRValue = taskLTR
        let sessionLTRValue = sessionIDLTR
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 900_000_000)
            await MainActor.run {
                guard let self, self.sessionIDLTR == sessionLTRValue else { return }
                taskLTRValue?.cancel()
                self.taskLTR = nil
                if self.transcriptLTR.isEmpty, self.errorMessageLTR == nil {
                    self.errorMessageLTR = "没有检测到语音，请再试一次"
                }
            }
        }
    }

    func resetLTR() {
        stopLTR()
        transcriptLTR = ""
        errorMessageLTR = nil
        permissionMessageLTR = nil
    }

    private func finishRecognitionLTR(sessionIDLTR: UUID) {
        guard self.sessionIDLTR == sessionIDLTR else { return }
        isRecordingLTR = false
        if tapInstalledLTR {
            audioEngineLTR.inputNode.removeTap(onBus: 0)
            tapInstalledLTR = false
        }
        if audioEngineLTR.isRunning {
            audioEngineLTR.stop()
        }
        requestLTR?.endAudio()
        sinkLTR.setRequestLTR(nil)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        taskLTR = nil
    }

    private func cleanupLTR() {
        if tapInstalledLTR {
            audioEngineLTR.inputNode.removeTap(onBus: 0)
            tapInstalledLTR = false
        }
        if audioEngineLTR.isRunning {
            audioEngineLTR.stop()
        }
        sinkLTR.setRequestLTR(nil)
        taskLTR?.cancel()
        taskLTR = nil
        isRecordingLTR = false
    }

    private func requestMicrophoneLTR() async -> Bool {
        if #available(iOS 17.0, *) {
            return await AVAudioApplication.requestRecordPermission()
        } else {
            return await withCheckedContinuation { continuationLTR in
                AVAudioSession.sharedInstance().requestRecordPermission { grantedLTR in
                    continuationLTR.resume(returning: grantedLTR)
                }
            }
        }
    }

    private func requestSpeechLTR() async -> Bool {
        let statusLTR = await withCheckedContinuation { continuationLTR in
            SFSpeechRecognizer.requestAuthorization { statusLTR in
                continuationLTR.resume(returning: statusLTR)
            }
        }
        return statusLTR == .authorized
    }

    nonisolated private static func mapRecognitionErrorLTR(_ error: Error?) -> String? {
        guard let error else { return nil }
        let nsErrorLTR = error as NSError
        if nsErrorLTR.domain == "kAFAssistantErrorDomain" || nsErrorLTR.domain == "kLSRErrorDomain" {
            if nsErrorLTR.code == 1110 || nsErrorLTR.code == 203 || nsErrorLTR.code == 1101 {
                return nil
            }
        }
        return "语音识别失败，请重试"
    }
}
