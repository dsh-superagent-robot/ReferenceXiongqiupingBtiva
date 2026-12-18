// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor TranslationLTRService {
    private let volcanoLTRClient: VolcanoLTRClient
    private let multiModelLTRClient: AIMultiModelLTRClient
    private let offlineLTRService: GoogleOfflineLTRService

    init(
        volcanoLTRClient: VolcanoLTRClient = VolcanoLTRClient(),
        multiModelLTRClient: AIMultiModelLTRClient = AIMultiModelLTRClient(),
        offlineLTRService: GoogleOfflineLTRService = GoogleOfflineLTRService()
    ) {
        self.volcanoLTRClient = volcanoLTRClient
        self.multiModelLTRClient = multiModelLTRClient
        self.offlineLTRService = offlineLTRService
    }

    func translateLTR(_ requestLTRValue: TranslationLTRRequest) async throws -> TranslationLTRResult {
        let trimmedLTRValue = requestLTRValue.requestLTRText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTRValue.isEmpty else { throw AppLTRError.invalidLTRInput }
        if requestLTRValue.requestLTRSourceCode != "auto",
           requestLTRValue.requestLTRSourceCode == requestLTRValue.requestLTRTargetCode {
            throw AppLTRError.languageLTRUnavailable
        }
        if requestLTRValue.requestLTRPreferOffline {
            let offlineLTRValue = try await offlineLTRService.translateLTR(
                textLTRValue: trimmedLTRValue,
                sourceLTRCode: requestLTRValue.requestLTRSourceCode,
                targetLTRCode: requestLTRValue.requestLTRTargetCode
            )
            return TranslationLTRResult(
                resultLTRTranslatedText: offlineLTRValue,
                resultLTRDetectedSourceCode: requestLTRValue.requestLTRSourceCode,
                resultLTRTransliteration: "",
                resultLTRMeaning: "",
                resultLTRContexts: [],
                resultLTRUsedOffline: true,
                resultLTRModel: requestLTRValue.requestLTRModel
            )
        }

        if requestLTRValue.requestLTRModel != .volcanoLTR {
            let chunksLTRValue = chunkLTR(trimmedLTRValue, maximumLTR: 4000)
            var translationsLTRValue: [String] = []
            for chunkLTRValue in chunksLTRValue {
                let resultLTRValue = try await multiModelLTRClient.translateLTR(
                    textLTRValue: chunkLTRValue,
                    sourceLTRCode: requestLTRValue.requestLTRSourceCode,
                    targetLTRCode: requestLTRValue.requestLTRTargetCode,
                    modelLTRValue: requestLTRValue.requestLTRModel
                )
                translationsLTRValue.append(resultLTRValue.translation)
            }
            let detectedLTRValue = requestLTRValue.requestLTRSourceCode == "auto"
                ? (LanguageLTRCatalog.detectLTR(trimmedLTRValue)?.langLTRCode ?? "")
                : requestLTRValue.requestLTRSourceCode
            return TranslationLTRResult(
                resultLTRTranslatedText: translationsLTRValue.joined(separator: "\n"),
                resultLTRDetectedSourceCode: detectedLTRValue,
                resultLTRTransliteration: "",
                resultLTRMeaning: "",
                resultLTRContexts: [],
                resultLTRUsedOffline: false,
                resultLTRModel: requestLTRValue.requestLTRModel
            )
        }

        let chunksLTRValue: [String]
        if trimmedLTRValue.count < 1501 {
            chunksLTRValue = [trimmedLTRValue]
        } else {
            chunksLTRValue = chunkLTR(trimmedLTRValue, maximumLTR: 1500)
        }
        var translationsLTRValue: [String] = []
        var detectedLTRValue: String?
        var batchLTRValue: [String] = []
        var batchLengthLTR = 0
        for chunkLTRValue in chunksLTRValue {
            if batchLTRValue.count >= 16 || batchLengthLTR + chunkLTRValue.count > 5000 {
                let resultLTRValue = try await volcanoLTRClient.translateLTR(
                    textsLTRValue: batchLTRValue,
                    sourceLTRCode: requestLTRValue.requestLTRSourceCode,
                    targetLTRCode: requestLTRValue.requestLTRTargetCode
                )
                translationsLTRValue.append(contentsOf: resultLTRValue.translations)
                if detectedLTRValue == nil { detectedLTRValue = resultLTRValue.detectedSourceLTR }
                batchLTRValue.removeAll(keepingCapacity: true)
                batchLengthLTR = 0
            }
            batchLTRValue.append(chunkLTRValue)
            batchLengthLTR += chunkLTRValue.count
        }
        if !batchLTRValue.isEmpty {
            let resultLTRValue = try await volcanoLTRClient.translateLTR(
                textsLTRValue: batchLTRValue,
                sourceLTRCode: requestLTRValue.requestLTRSourceCode,
                targetLTRCode: requestLTRValue.requestLTRTargetCode
            )
            translationsLTRValue.append(contentsOf: resultLTRValue.translations)
            if detectedLTRValue == nil { detectedLTRValue = resultLTRValue.detectedSourceLTR }
        }
        guard !translationsLTRValue.isEmpty else { throw AppLTRError.emptyLTRTranslation }
        let resolvedDetectedLTRValue = requestLTRValue.requestLTRSourceCode == "auto"
            ? (detectedLTRValue ?? LanguageLTRCatalog.detectLTR(trimmedLTRValue)?.langLTRCode ?? "")
            : requestLTRValue.requestLTRSourceCode
        return TranslationLTRResult(
            resultLTRTranslatedText: translationsLTRValue.joined(separator: "\n"),
            resultLTRDetectedSourceCode: resolvedDetectedLTRValue,
            resultLTRTransliteration: "",
            resultLTRMeaning: "",
            resultLTRContexts: [],
            resultLTRUsedOffline: false,
            resultLTRModel: requestLTRValue.requestLTRModel
        )
    }

    func transcribeOfflineLTR(
        textLTRValue: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        try await offlineLTRService.translateLTR(
            textLTRValue: textLTRValue,
            sourceLTRCode: sourceLTRCode,
            targetLTRCode: targetLTRCode
        )
    }

    func offlineStatusLTR(_ codeLTRValue: String) async -> OfflineModelLTRStatus {
        await offlineLTRService.statusLTR(forLTRCode: codeLTRValue)
    }

    func downloadOfflineLTR(_ codeLTRValue: String) async throws {
        try await offlineLTRService.downloadLTR(codeLTRValue)
    }

    func deleteOfflineLTR(_ codeLTRValue: String) async throws {
        try await offlineLTRService.deleteLTR(codeLTRValue)
    }

    func supportedOfflineLTR() async -> [String] {
        await offlineLTRService.supportedLTRCodes()
    }

    private func chunkLTR(_ textLTRValue: String, maximumLTR: Int) -> [String] {
        guard textLTRValue.count > maximumLTR else { return [textLTRValue] }
        var chunksLTRValue: [String] = []
        var currentLTRValue = ""
        let linesLTRValue = textLTRValue.components(separatedBy: .newlines)
        for lineLTRValue in linesLTRValue {
            let segmentsLTRValue = splitLongLTRLine(lineLTRValue, maximumLTR: maximumLTR)
            for segmentLTRValue in segmentsLTRValue {
                let candidateLTRValue = currentLTRValue.isEmpty ? segmentLTRValue : currentLTRValue + "\n" + segmentLTRValue
                if candidateLTRValue.count > maximumLTR {
                    if !currentLTRValue.isEmpty {
                        chunksLTRValue.append(currentLTRValue)
                        currentLTRValue = ""
                    }
                    if segmentLTRValue.count > maximumLTR {
                        chunksLTRValue.append(contentsOf: splitByCharactersLTR(segmentLTRValue, maximumLTR: maximumLTR))
                    } else {
                        currentLTRValue = segmentLTRValue
                    }
                } else {
                    currentLTRValue = candidateLTRValue
                }
            }
        }
        if !currentLTRValue.isEmpty {
            chunksLTRValue.append(currentLTRValue)
        }
        return chunksLTRValue.isEmpty ? [textLTRValue] : chunksLTRValue
    }

    private func splitLongLTRLine(_ lineLTRValue: String, maximumLTR: Int) -> [String] {
        guard lineLTRValue.count > maximumLTR else { return [lineLTRValue] }
        var resultLTRValue: [String] = []
        let sentenceSeparatorsLTR = CharacterSet(charactersIn: "。！？.!?；;")
        var currentLTRValue = ""
        for characterLTRValue in lineLTRValue {
            currentLTRValue.append(characterLTRValue)
            if sentenceSeparatorsLTR.contains(String(characterLTRValue).unicodeScalars.first!),
               currentLTRValue.count >= 200 {
                resultLTRValue.append(currentLTRValue)
                currentLTRValue = ""
            }
            if currentLTRValue.count >= maximumLTR {
                resultLTRValue.append(currentLTRValue)
                currentLTRValue = ""
            }
        }
        if !currentLTRValue.isEmpty { resultLTRValue.append(currentLTRValue) }
        return resultLTRValue
    }

    private func splitByCharactersLTR(_ textLTRValue: String, maximumLTR: Int) -> [String] {
        var resultLTRValue: [String] = []
        var currentLTRValue = ""
        for characterLTRValue in textLTRValue {
            currentLTRValue.append(characterLTRValue)
            if currentLTRValue.count >= maximumLTR {
                resultLTRValue.append(currentLTRValue)
                currentLTRValue = ""
            }
        }
        if !currentLTRValue.isEmpty { resultLTRValue.append(currentLTRValue) }
        return resultLTRValue
    }
}
