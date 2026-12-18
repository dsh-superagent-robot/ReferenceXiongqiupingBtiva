// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

enum EditLTRRules {
    static func validateLTROverview(_ currentLTROverview: TranslationsLTRSnapshot) throws {
        guard currentLTROverview.snapshotLTRRevision >= 0 else { throw AppLTRError.corruptLTRData }
        guard Set(currentLTROverview.snapshotLTRRecords.map(\.id)).count == currentLTROverview.snapshotLTRRecords.count else {
            throw AppLTRError.duplicateLTRID
        }
        guard currentLTROverview.snapshotLTRRecords.allSatisfy({
            !$0.recordLTRSourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !$0.recordLTRTargetText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }) else { throw AppLTRError.emptyLTRTitle }
    }

    static func applyLTRChange(
        _ applyLTREdit: TranslationsLTRChange,
        toLTROverview inputLTRSource: TranslationsLTRSnapshot
    ) throws -> TranslationsLTRSnapshot {
        try validateLTROverview(inputLTRSource)
        var nextLTRValue = inputLTRSource
        switch applyLTREdit {
        case .saveLTRRecord(var currentLTRRecord):
            currentLTRRecord.recordLTRSourceText = currentLTRRecord.recordLTRSourceText.trimmingCharacters(in: .whitespacesAndNewlines)
            currentLTRRecord.recordLTRTargetText = currentLTRRecord.recordLTRTargetText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !currentLTRRecord.recordLTRSourceText.isEmpty || !currentLTRRecord.recordLTRTargetText.isEmpty else {
                throw AppLTRError.emptyLTRTitle
            }
            currentLTRRecord.recordLTRDateUpdate = Date()
            if let indexLTRValue = nextLTRValue.snapshotLTRRecords.firstIndex(where: { $0.id == currentLTRRecord.id }) {
                nextLTRValue.snapshotLTRRecords[indexLTRValue] = currentLTRRecord
            } else {
                nextLTRValue.snapshotLTRRecords.append(currentLTRRecord)
            }
        case .deleteLTRRecord(let recordLTRID):
            guard nextLTRValue.snapshotLTRRecords.contains(where: { $0.id == recordLTRID }) else {
                throw AppLTRError.notLTRFound
            }
            nextLTRValue.snapshotLTRRecords.removeAll { $0.id == recordLTRID }
        case .toggleLTRFavorite(let recordLTRID):
            guard let indexLTRValue = nextLTRValue.snapshotLTRRecords.firstIndex(where: { $0.id == recordLTRID }) else {
                throw AppLTRError.notLTRFound
            }
            nextLTRValue.snapshotLTRRecords[indexLTRValue].recordLTRIsFavorite.toggle()
            nextLTRValue.snapshotLTRRecords[indexLTRValue].recordLTRDateUpdate = Date()
        }
        return nextLTRValue
    }

    static func sortedLTROverview(
        _ currentLTROverview: TranslationsLTRSnapshot,
        favoritesOnlyLTR: Bool = false,
        queryLTR: String = ""
    ) -> [TranslationsLTRRecord] {
        let trimmedLTRQuery = queryLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        return currentLTROverview.snapshotLTRRecords
            .filter { recordLTRValue in
                if favoritesOnlyLTR && !recordLTRValue.recordLTRIsFavorite { return false }
                guard !trimmedLTRQuery.isEmpty else { return true }
                return recordLTRValue.recordLTRSourceText.localizedCaseInsensitiveContains(trimmedLTRQuery)
                    || recordLTRValue.recordLTRTargetText.localizedCaseInsensitiveContains(trimmedLTRQuery)
            }
            .sorted { $0.recordLTRDateUpdate > $1.recordLTRDateUpdate }
    }
}
