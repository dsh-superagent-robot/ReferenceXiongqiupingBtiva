// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

struct TranslationsLTRRecord: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    var recordLTRSourceText: String
    var recordLTRTargetText: String
    var recordLTRTransliteration: String
    var recordLTRMeaning: String
    var recordLTRSourceLanguageCode: String
    var recordLTRTargetLanguageCode: String
    var recordLTRSourceName: String
    var recordLTRTargetName: String
    var recordLTRTextSource: String
    var recordLTRVoiceSource: String
    var recordLTRCategory: String
    var recordLTRIsFavorite: Bool
    var recordLTRDateCreate: Date
    var recordLTRDateUpdate: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case recordLTRSourceText = "sourceText"
        case recordLTRTargetText = "targetText"
        case recordLTRTransliteration = "transliteration"
        case recordLTRMeaning = "meaning"
        case recordLTRSourceLanguageCode = "sourceLanguage"
        case recordLTRTargetLanguageCode = "targetLanguage"
        case recordLTRSourceName = "sourceName"
        case recordLTRTargetName = "targetName"
        case recordLTRTextSource = "textSource"
        case recordLTRVoiceSource = "voiceSource"
        case recordLTRCategory = "category"
        case recordLTRIsFavorite = "isFavorite"
        case recordLTRDateCreate = "dateCreate"
        case recordLTRDateUpdate = "dateUpdate"
    }
}
