// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

/// A feature module is a self-contained capability owned by the microkernel.
/// The host only stores an identifier and the module's business API.
protocol FeatureLTRAPI: Sendable {
    var featureLTRIdentifier: String { get }
    var featureLTRTitle: String { get }
    var featureLTRSummary: String { get }
    var featureLTRSymbol: String { get }
    var featureLTRGroup: String { get }
}

protocol TranslationsLTRAPI: FeatureLTRAPI {
    func loadLTROverview() async throws -> TranslationsLTRSnapshot
    func applyLTRChange(_ commandLTRValue: TranslationsLTRChange) async throws -> TranslationsLTRSnapshot
    func translateLTR(_ requestLTRValue: TranslationLTRRequest) async throws -> TranslationLTRResult
    func transliterateLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String
    func contextualInfoLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> [ContextualInfoLTRItem]
    func alternativeLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String
    func suggestionsLTR(preferredLTRCode: String) async throws -> [String]
    func writingLTR(
        inputLTRText: String,
        optionLTRValue: WritingLTROption,
        previousLTRText: String?
    ) async throws -> String
}

protocol ChatLTRAPI: FeatureLTRAPI {
    func streamLTRReply(
        messagesLTRValue: [ChatLTRMessage],
        deepThinkingLTR: Bool,
        onDeltaLTR: @Sendable (ChatLTRDelta) async -> Void
    ) async throws -> String
    func followUpsLTR(forLTRText: String) async -> [String]
    func resetLTRConversation() async
}

protocol CameraLTRAPI: FeatureLTRAPI {
    func translateLTRImage(_ imageLTRValue: Data, targetLTRCode: String) async throws -> CameraTranslationLTRResult
    func recognizeLTRText(_ imageLTRValue: Data) async throws -> [String]
}

protocol VoiceLTRAPI: FeatureLTRAPI {
    func translateLTRSpeech(_ textLTRValue: String, sourceLTRCode: String, targetLTRCode: String) async throws -> TranslationLTRResult
}

protocol OfflineLTRAPI: FeatureLTRAPI {
    func statusLTR(forLTRCode: String) async -> OfflineModelLTRStatus
    func refreshLTRStatuses() async -> [String: OfflineModelLTRStatus]
    func downloadLTR(_ codeLTRValue: String) async throws
    func deleteLTR(_ codeLTRValue: String) async throws
    func translateOfflineLTR(_ textLTRValue: String, sourceLTRCode: String, targetLTRCode: String) async throws -> String
}

protocol MembershipLTRAPI: FeatureLTRAPI {
    var isProLTR: Bool { get }
    func remainingLTR(forLTRFeature: QuotaLTRFeature) async -> Int
}
