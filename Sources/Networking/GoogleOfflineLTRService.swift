// Architecture: MicrokernelModules
// Layer: Data

import Foundation
import MLKitTranslate

actor GoogleOfflineLTRService {
    private var translatorsLTR: [String: Translator] = [:]
    private var downloadProgressLTR: [String: Progress] = [:]

    func statusLTR(forLTRCode codeLTRValue: String) -> OfflineModelLTRStatus {
        guard let languageLTRValue = mlkitLanguageLTR(codeLTRValue) else {
            return .unsupportedLTR
        }
        if languageLTRValue == TranslateLanguage.english {
            return .downloadedLTR
        }
        if let progressLTRValue = downloadProgressLTR[codeLTRValue],
           !progressLTRValue.isFinished,
           !progressLTRValue.isCancelled {
            return .downloadingLTR(max(0, min(1, progressLTRValue.fractionCompleted)))
        }
        let downloadedLTRValue = ModelManager.modelManager().downloadedTranslateModels
        if downloadedLTRValue.contains(where: { $0.language == languageLTRValue }) {
            return .downloadedLTR
        }
        return .notDownloadedLTR
    }

    func downloadLTR(_ codeLTRValue: String) async throws {
        guard let languageLTRValue = mlkitLanguageLTR(codeLTRValue) else {
            throw AppLTRError.offlineLTRError("当前语言不支持 Google 离线翻译")
        }
        if languageLTRValue == TranslateLanguage.english {
            return
        }
        let modelLTRValue = TranslateRemoteModel.translateRemoteModel(language: languageLTRValue)
        let conditionsLTRValue = ModelDownloadConditions(allowsCellularAccess: true, allowsBackgroundDownloading: true)
        let progressLTRValue = ModelManager.modelManager().download(modelLTRValue, conditions: conditionsLTRValue)
        downloadProgressLTR[codeLTRValue] = progressLTRValue
        defer { downloadProgressLTR.removeValue(forKey: codeLTRValue) }
        for _ in 0..<120 {
            if ModelManager.modelManager().isModelDownloaded(modelLTRValue) {
                return
            }
            try Task.checkCancellation()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        throw AppLTRError.offlineLTRError("离线语言包下载超时，请稍后重试")
    }

    func deleteLTR(_ codeLTRValue: String) async throws {
        guard let languageLTRValue = mlkitLanguageLTR(codeLTRValue) else {
            throw AppLTRError.offlineLTRError("当前语言不支持 Google 离线翻译")
        }
        guard languageLTRValue != TranslateLanguage.english else { return }
        let modelLTRValue = TranslateRemoteModel.translateRemoteModel(language: languageLTRValue)
        try await withCheckedThrowingContinuation { (continuationLTR: CheckedContinuation<Void, Error>) in
            ModelManager.modelManager().deleteDownloadedModel(modelLTRValue) { errorLTRValue in
                if let errorLTRValue {
                    continuationLTR.resume(throwing: AppLTRError.offlineLTRError(errorLTRValue.localizedDescription))
                } else {
                    continuationLTR.resume()
                }
            }
        }
        for keyLTRValue in translatorsLTR.keys where keyLTRValue.contains(codeLTRValue) {
            translatorsLTR.removeValue(forKey: keyLTRValue)
        }
    }

    func translateLTR(
        textLTRValue: String,
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> String {
        let trimmedLTRValue = textLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTRValue.isEmpty else { throw AppLTRError.invalidLTRInput }
        guard sourceLTRCode != "auto" else {
            throw AppLTRError.offlineLTRError("离线翻译暂不支持自动检测，请手动选择源语言")
        }
        guard sourceLTRCode != targetLTRCode else {
            throw AppLTRError.offlineLTRError("源语言和目标语言不能相同")
        }
        guard let sourceLanguageLTRValue = mlkitLanguageLTR(sourceLTRCode),
              let targetLanguageLTRValue = mlkitLanguageLTR(targetLTRCode) else {
            throw AppLTRError.offlineLTRError("当前语言不支持 Google 离线翻译")
        }
        let keyLTRValue = "\(sourceLTRCode)-\(targetLTRCode)"
        let translatorLTRValue: Translator
        if let cachedLTRValue = translatorsLTR[keyLTRValue] {
            translatorLTRValue = cachedLTRValue
        } else {
            let optionsLTRValue = TranslatorOptions(
                sourceLanguage: sourceLanguageLTRValue,
                targetLanguage: targetLanguageLTRValue
            )
            translatorLTRValue = Translator.translator(options: optionsLTRValue)
            translatorsLTR[keyLTRValue] = translatorLTRValue
        }
        try await downloadModelIfNeededLTR(translatorLTRValue)
        let resultLTRValue = try await translateWithTranslatorLTR(translatorLTRValue, textLTRValue: trimmedLTRValue)
        let trimmedResultLTRValue = resultLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedResultLTRValue.isEmpty else {
            throw AppLTRError.offlineLTRError("离线翻译结果为空")
        }
        return trimmedResultLTRValue
    }

    func supportedLTRCodes() -> [String] {
        let allLTRValue = TranslateLanguage.allLanguages()
        return LanguageLTRCatalog.allLTR
            .filter { language in
                guard let tagLTRValue = LanguageLTRCatalog.mlkitTagLTR(language.langLTRCode) else { return false }
                return allLTRValue.contains(TranslateLanguage(rawValue: tagLTRValue))
            }
            .map(\.langLTRCode)
    }

    private func mlkitLanguageLTR(_ codeLTRValue: String) -> TranslateLanguage? {
        guard let tagLTRValue = LanguageLTRCatalog.mlkitTagLTR(codeLTRValue) else { return nil }
        let languageLTRValue = TranslateLanguage(rawValue: tagLTRValue)
        guard TranslateLanguage.allLanguages().contains(languageLTRValue) else { return nil }
        return languageLTRValue
    }

    private func downloadModelIfNeededLTR(_ translatorLTRValue: Translator) async throws {
        try await withCheckedThrowingContinuation { (continuationLTR: CheckedContinuation<Void, Error>) in
            translatorLTRValue.downloadModelIfNeeded { errorLTRValue in
                if let errorLTRValue {
                    continuationLTR.resume(throwing: AppLTRError.offlineLTRError(errorLTRValue.localizedDescription))
                } else {
                    continuationLTR.resume()
                }
            }
        }
    }

    private func translateWithTranslatorLTR(_ translatorLTRValue: Translator, textLTRValue: String) async throws -> String {
        try await withCheckedThrowingContinuation { (continuationLTR: CheckedContinuation<String, Error>) in
            translatorLTRValue.translate(textLTRValue) { resultLTRValue, errorLTRValue in
                if let errorLTRValue {
                    continuationLTR.resume(throwing: AppLTRError.offlineLTRError(errorLTRValue.localizedDescription))
                } else if let resultLTRValue {
                    continuationLTR.resume(returning: resultLTRValue)
                } else {
                    continuationLTR.resume(throwing: AppLTRError.offlineLTRError("离线翻译结果为空"))
                }
            }
        }
    }
}
