// Architecture: MicrokernelModules
// Layer: Data

import Foundation

struct RemoteLTRRecords: Sendable {
    let sessionLTRValue: URLSession

    init(sessionLTRValue: URLSession = .shared) {
        self.sessionLTRValue = sessionLTRValue
    }

    func fetchLTRRecords(fromLTRSource endpointLTRValue: URL) async throws -> [TranslationsLTRRecord] {
        guard endpointLTRValue.scheme?.lowercased() == "https" else {
            throw URLError(.unsupportedURL)
        }
        let (bytesLTRValue, responseLTRValue) = try await sessionLTRValue.bytes(from: endpointLTRValue)
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse,
              httpLTRValue.statusCode == 200 else { throw URLError(.badServerResponse) }
        var dataLTRValue = Data()
        for try await byteLTRValue in bytesLTRValue {
            guard dataLTRValue.count < 2 * 1_024 * 1_024 else {
                throw URLError(.dataLengthExceedsMaximum)
            }
            dataLTRValue.append(byteLTRValue)
        }
        let recordsLTRValue = try JSONDecoder().decode([TranslationsLTRRecord].self, from: dataLTRValue)
        try EditLTRRules.validateLTROverview(
            TranslationsLTRSnapshot(snapshotLTRRevision: 0, snapshotLTRRecords: recordsLTRValue)
        )
        return recordsLTRValue
    }
}
