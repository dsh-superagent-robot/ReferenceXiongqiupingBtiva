// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor FileLTRStorage: TranslationsLTRRepository {
    private let fileLTRURL: URL
    private var cachedLTROverview: TranslationsLTRSnapshot?

    init(fileLTRURL: URL) {
        self.fileLTRURL = fileLTRURL
    }

    nonisolated static func defaultLTRFileURL() -> URL {
        let supportLTRURL = (try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? FileManager.default.temporaryDirectory
        let identityLTRValue = Bundle.main.bundleIdentifier ?? "ReferenceXiongqiupingBtiva"
        return supportLTRURL
            .appendingPathComponent(identityLTRValue, isDirectory: true)
            .appendingPathComponent("plan-n-translations.json")
    }

    func loadLTROverview() throws -> TranslationsLTRSnapshot {
        if let cachedLTROverview { return cachedLTROverview }
        guard FileManager.default.fileExists(atPath: fileLTRURL.path) else {
            let emptyLTROverview = TranslationsLTRSnapshot.emptyLTRValue
            cachedLTROverview = emptyLTROverview
            return emptyLTROverview
        }
        let dataLTRValue = try Data(contentsOf: fileLTRURL)
        do {
            let envelopeLTRValue = try JSONDecoder().decode(DiskLTREnvelope.self, from: dataLTRValue)
            guard envelopeLTRValue.schemaLTRVersion == 1 else { throw AppLTRError.corruptLTRData }
            try EditLTRRules.validateLTROverview(envelopeLTRValue.currentLTROverview)
            cachedLTROverview = envelopeLTRValue.currentLTROverview
            return envelopeLTRValue.currentLTROverview
        } catch let error as AppLTRError {
            throw error
        } catch {
            throw AppLTRError.corruptLTRData
        }
    }

    func commitLTRChange(
        _ candidateLTROverview: TranslationsLTRSnapshot,
        expectedLTRRevision: Int
    ) throws -> TranslationsLTRSnapshot {
        let savedLTROverview = try loadLTROverview()
        guard savedLTROverview.snapshotLTRRevision == expectedLTRRevision,
              candidateLTROverview.snapshotLTRRevision == expectedLTRRevision,
              expectedLTRRevision < Int.max else {
            throw AppLTRError.conflictLTRValue
        }
        try EditLTRRules.validateLTROverview(candidateLTROverview)
        var nextLTROverview = candidateLTROverview
        nextLTROverview.snapshotLTRRevision += 1
        let envelopeLTRValue = DiskLTREnvelope(schemaLTRVersion: 1, currentLTROverview: nextLTROverview)
        let encoderLTRValue = JSONEncoder()
        encoderLTRValue.outputFormatting = [.sortedKeys]
        let payloadLTRValue = try encoderLTRValue.encode(envelopeLTRValue)
        try FileManager.default.createDirectory(
            at: fileLTRURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try payloadLTRValue.write(to: fileLTRURL, options: .atomic)
        cachedLTROverview = nextLTROverview
        return nextLTROverview
    }
}
