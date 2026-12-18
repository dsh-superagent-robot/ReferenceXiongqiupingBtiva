// Architecture: MicrokernelModules
// Layer: Data

import Foundation

struct DiskLTREnvelope: Codable, Sendable {
    let schemaLTRVersion: Int
    let currentLTROverview: TranslationsLTRSnapshot

    private enum CodingKeys: String, CodingKey {
        case schemaLTRVersion = "schemaVersion"
        case currentLTROverview = "snapshot"
    }
}
