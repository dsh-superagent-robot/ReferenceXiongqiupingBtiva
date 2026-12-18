// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

enum TranslationsLTRChange: Codable, Equatable, Sendable {
    case saveLTRRecord(TranslationsLTRRecord)
    case deleteLTRRecord(UUID)
    case toggleLTRFavorite(UUID)

    private enum CodingKeys: String, CodingKey {
        case saveLTRRecord = "save"
        case deleteLTRRecord = "delete"
        case toggleLTRFavorite = "toggleFavorite"
    }
}
