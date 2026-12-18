// Architecture: MicrokernelModules
// Layer: Application

import Foundation

actor TranslationsLTRFeature: TranslationsLTRAPI {
    nonisolated let featureLTRIdentifier = "translations"
    nonisolated let featureLTRTitle = "文本翻译"
    nonisolated let featureLTRSummary = "输入文字，立即获得译文、音译与语境信息"
    nonisolated let featureLTRSymbol = "character.bubble.fill"
    nonisolated let featureLTRGroup = "核心功能"

    private let dataLTRRepository: any TranslationsLTRRepository
    private let translationLTRService: TranslationLTRService
    private let aiLTRService: AIServiceLTR

    init(
        dataLTRRepository: any TranslationsLTRRepository,
        translationLTRService: TranslationLTRService = TranslationLTRService(),
        aiLTRService: AIServiceLTR = AIServiceLTR()
    ) {
        self.dataLTRRepository = dataLTRRepository
        self.translationLTRService = translationLTRService
        self.aiLTRService = aiLTRService
    }

    func loadLTROverview() async throws -> TranslationsLTRSnapshot {
        try await dataLTRRepository.loadLTROverview()
    }

    func applyLTRChange(_ commandLTRValue: TranslationsLTRChange) async throws -> TranslationsLTRSnapshot {
        try await CommitLTROperation.runLTROperation(dataLTRRepository, commandLTRValue)
    }

    func translateLTR(_ requestLTRValue: TranslationLTRRequest) async throws -> TranslationLTRResult {
        try await translationLTRService.translateLTR(requestLTRValue)
    }

    func transliterateLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        try await aiLTRService.transliterateLTR(
            sourceLTRText: sourceLTRText,
            translatedLTRText: translatedLTRText,
            sourceLTRCode: sourceLTRCode,
            targetLTRCode: targetLTRCode
        )
    }

    func contextualInfoLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> [ContextualInfoLTRItem] {
        await aiLTRService.contextualInfoLTR(
            sourceLTRText: sourceLTRText,
            translatedLTRText: translatedLTRText,
            sourceLTRCode: sourceLTRCode,
            targetLTRCode: targetLTRCode,
            categoriesLTR: [.examplesLTR, .synonymsLTR, .dictionaryLTR]
        )
    }

    func alternativeLTR(
        sourceLTRText: String,
        translatedLTRText: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        try await aiLTRService.alternativeLTR(
            sourceLTRText: sourceLTRText,
            translatedLTRText: translatedLTRText,
            sourceLTRCode: sourceLTRCode,
            targetLTRCode: targetLTRCode
        )
    }

    func suggestionsLTR(preferredLTRCode: String) async throws -> [String] {
        do {
            return try await aiLTRService.suggestionsLTR(preferredLTRCode: preferredLTRCode)
        } catch {
            let fallbackLTRValue: [String]
            switch preferredLTRCode {
            case "zh":
                fallbackLTRValue = ["早上好", "今天天气怎么样", "附近有餐厅吗", "请帮我点一杯咖啡", "这个多少钱"]
            case "ja":
                fallbackLTRValue = ["おはようございます", "今日の天気は？", "近くにレストランはありますか", "コーヒーをください", "これはいくらですか"]
            case "en":
                fallbackLTRValue = ["Good morning", "How is the weather today?", "Any restaurants nearby?", "Coffee, please", "How much is this?"]
            case "es":
                fallbackLTRValue = ["Buenos días", "¿Cómo está el clima?", "¿Hay un restaurante cerca?", "Un café, por favor", "¿Cuánto cuesta esto?"]
            case "fr":
                fallbackLTRValue = ["Bonjour", "Quel temps fait-il ?", "Y a-t-il un restaurant près d'ici ?", "Un café, s'il vous plaît", "Combien ça coûte ?"]
            default:
                fallbackLTRValue = ["Hello", "Thank you", "Where is the station?", "How much is this?", "Good night"]
            }
            return fallbackLTRValue
        }
    }

    func writingLTR(
        inputLTRText: String,
        optionLTRValue: WritingLTROption,
        previousLTRText: String?
    ) async throws -> String {
        try await aiLTRService.writingLTR(
            inputLTRText: inputLTRText,
            optionLTRValue: optionLTRValue,
            previousLTRText: previousLTRText
        )
    }

}
