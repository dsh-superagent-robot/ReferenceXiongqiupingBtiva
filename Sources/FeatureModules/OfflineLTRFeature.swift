// Architecture: MicrokernelModules
// Layer: Application

import Foundation

actor OfflineLTRFeature: OfflineLTRAPI {
    nonisolated let featureLTRIdentifier = "offline"
    nonisolated let featureLTRTitle = "离线语言包"
    nonisolated let featureLTRSummary = "下载语言包，无网络时也能完成翻译"
    nonisolated let featureLTRSymbol = "arrow.down.circle.fill"
    nonisolated let featureLTRGroup = "工具"

    private let translationLTRService: TranslationLTRService

    init(translationLTRService: TranslationLTRService = TranslationLTRService()) {
        self.translationLTRService = translationLTRService
    }

    func statusLTR(forLTRCode codeLTRValue: String) async -> OfflineModelLTRStatus {
        await translationLTRService.offlineStatusLTR(codeLTRValue)
    }

    func refreshLTRStatuses() async -> [String: OfflineModelLTRStatus] {
        let supportedLTRValue = Set(await translationLTRService.supportedOfflineLTR())
        var resultLTRValue: [String: OfflineModelLTRStatus] = [:]
        for languageLTRValue in LanguageLTRCatalog.allLTR {
            if !supportedLTRValue.contains(languageLTRValue.langLTRCode) {
                resultLTRValue[languageLTRValue.langLTRCode] = .unsupportedLTR
            } else {
                resultLTRValue[languageLTRValue.langLTRCode] = await translationLTRService.offlineStatusLTR(languageLTRValue.langLTRCode)
            }
        }
        return resultLTRValue
    }

    func downloadLTR(_ codeLTRValue: String) async throws {
        try await translationLTRService.downloadOfflineLTR(codeLTRValue)
    }

    func deleteLTR(_ codeLTRValue: String) async throws {
        try await translationLTRService.deleteOfflineLTR(codeLTRValue)
    }

    func translateOfflineLTR(
        _ textLTRValue: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        try await translationLTRService.transcribeOfflineLTR(
            textLTRValue: textLTRValue,
            sourceLTRCode: sourceLTRCode,
            targetLTRCode: targetLTRCode
        )
    }
}
