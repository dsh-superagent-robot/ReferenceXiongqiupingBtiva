// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import AVFoundation

@MainActor
final class SpeechSynthesizerLTR: NSObject, ObservableObject {
    static let sharedLTR = SpeechSynthesizerLTR()

    @Published private(set) var isSpeakingLTR = false
    @Published private(set) var speakingTextLTR = ""

    private let synthesizerLTR = AVSpeechSynthesizer()
    private var delegateProxyLTR: SpeechSynthesizerDelegateLTR?

    override private init() {
        super.init()
        let proxyLTR = SpeechSynthesizerDelegateLTR { [weak self] speakingLTR in
            Task { @MainActor in
                self?.isSpeakingLTR = speakingLTR
                if !speakingLTR { self?.speakingTextLTR = "" }
            }
        }
        delegateProxyLTR = proxyLTR
        synthesizerLTR.delegate = proxyLTR
    }

    func speakLTR(textLTRValue: String, languageCodeLTR: String) {
        let trimmedLTRValue = textLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTRValue.isEmpty, languageCodeLTR != "auto" else { return }
        stopLTR()
        let audioSessionLTR = AVAudioSession.sharedInstance()
        try? audioSessionLTR.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? audioSessionLTR.setActive(true)
        let utteranceLTR = AVSpeechUtterance(string: trimmedLTRValue)
        let localeLTR = LanguageLTRCatalog.speechLocaleLTR(languageCodeLTR)
        let aiVoiceEnabledLTR = UserDefaults.standard.object(forKey: "isAiVoicesEnabled") as? Bool ?? true
        let availableVoicesLTR = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == localeLTR }
        if aiVoiceEnabledLTR,
           let enhancedVoiceLTR = availableVoicesLTR.first(where: { $0.quality == .premium })
            ?? availableVoicesLTR.first(where: { $0.quality == .enhanced }) {
            utteranceLTR.voice = enhancedVoiceLTR
        } else {
            utteranceLTR.voice = AVSpeechSynthesisVoice(language: localeLTR)
        }
        utteranceLTR.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        utteranceLTR.volume = max(0.1, min(1, audioSessionLTR.outputVolume))
        speakingTextLTR = trimmedLTRValue
        isSpeakingLTR = true
        synthesizerLTR.speak(utteranceLTR)
    }

    func stopLTR() {
        if synthesizerLTR.isSpeaking {
            synthesizerLTR.stopSpeaking(at: .immediate)
        }
        isSpeakingLTR = false
        speakingTextLTR = ""
    }
}

private final class SpeechSynthesizerDelegateLTR: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    private let callbackLTR: @Sendable (Bool) -> Void

    init(callbackLTR: @escaping @Sendable (Bool) -> Void) {
        self.callbackLTR = callbackLTR
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        callbackLTR(true)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        callbackLTR(false)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        callbackLTR(false)
    }
}
