// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

protocol TranslationsLTRRepository: Sendable {
    func loadLTROverview() async throws -> TranslationsLTRSnapshot
    func commitLTRChange(
        _ candidateLTROverview: TranslationsLTRSnapshot,
        expectedLTRRevision: Int
    ) async throws -> TranslationsLTRSnapshot
}
