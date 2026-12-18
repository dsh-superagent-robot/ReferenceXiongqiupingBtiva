// Architecture: MicrokernelModules
// Layer: Application

import Foundation

enum CommitLTROperation {
    static func runLTROperation(
        _ dataLTRRepository: any TranslationsLTRRepository,
        _ applyLTREdit: TranslationsLTRChange
    ) async throws -> TranslationsLTRSnapshot {
        let inputLTROverview = try await dataLTRRepository.loadLTROverview()
        let candidateLTROverview = try EditLTRRules.applyLTRChange(applyLTREdit, toLTROverview: inputLTROverview)
        return try await dataLTRRepository.commitLTRChange(
            candidateLTROverview,
            expectedLTRRevision: inputLTROverview.snapshotLTRRevision
        )
    }
}
