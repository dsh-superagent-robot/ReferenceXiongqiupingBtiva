// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

struct TranslationsLTRSnapshot: Codable, Equatable, Sendable {
    var snapshotLTRRevision: Int
    var snapshotLTRRecords: [TranslationsLTRRecord]

    private enum CodingKeys: String, CodingKey {
        case snapshotLTRRevision = "revision"
        case snapshotLTRRecords = "records"
    }

    static var emptyLTRValue: TranslationsLTRSnapshot {
        TranslationsLTRSnapshot(snapshotLTRRevision: 0, snapshotLTRRecords: [])
    }
}
