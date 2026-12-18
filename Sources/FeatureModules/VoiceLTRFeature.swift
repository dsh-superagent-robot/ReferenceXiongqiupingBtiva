// Architecture: MicrokernelModules
// Layer: Application

import Foundation

actor VoiceLTRFeature: VoiceLTRAPI {
    nonisolated let featureLTRIdentifier = "voice"
    nonisolated let featureLTRTitle = "语音翻译"
    nonisolated let featureLTRSummary = "说话即可翻译，也支持面对面对话翻译"
    nonisolated let featureLTRSymbol = "waveform"
    nonisolated let featureLTRGroup = "核心功能"

    private let translationLTRService: TranslationLTRService

    init(translationLTRService: TranslationLTRService = TranslationLTRService()) {
        self.translationLTRService = translationLTRService
    }

    func translateLTRSpeech(
        _ textLTRValue: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> TranslationLTRResult {
        try await translationLTRService.translateLTR(
            TranslationLTRRequest(
                requestLTRText: textLTRValue,
                requestLTRSourceCode: sourceLTRCode,
                requestLTRTargetCode: targetLTRCode,
                requestLTRModel: .volcanoLTR,
                requestLTRPreferOffline: false,
                requestLTRTextSource: "voice"
            )
        )
    }
}
