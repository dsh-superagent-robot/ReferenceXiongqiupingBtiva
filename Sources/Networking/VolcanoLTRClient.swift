// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor VolcanoLTRClient {
    private let sessionLTRValue: URLSession

    init() {
        let configurationLTRValue = URLSessionConfiguration.default
        configurationLTRValue.timeoutIntervalForRequest = 30
        configurationLTRValue.timeoutIntervalForResource = 60
        self.sessionLTRValue = URLSession(configuration: configurationLTRValue)
    }

    func translateLTR(
        textsLTRValue: [String],
        sourceLTRCode: String,
        targetLTRCode: String
    ) async throws -> (translations: [String], detectedSourceLTR: String?) {
        guard !textsLTRValue.isEmpty, textsLTRValue.count <= 16 else {
            throw AppLTRError.invalidLTRInput
        }
        guard let targetCodeLTR = LanguageLTRCatalog.volcCodeLTR(targetLTRCode) else {
            throw AppLTRError.languageLTRUnavailable
        }
        let sourceCodeLTR: String?
        if sourceLTRCode == "auto" {
            sourceCodeLTR = nil
        } else {
            guard let normalizedLTR = LanguageLTRCatalog.volcCodeLTR(sourceLTRCode), normalizedLTR != targetCodeLTR else {
                throw AppLTRError.languageLTRUnavailable
            }
            sourceCodeLTR = normalizedLTR
        }
        let totalLengthLTR = textsLTRValue.reduce(0) { $0 + $1.count }
        guard totalLengthLTR <= 5000 else {
            throw AppLTRError.invalidLTRInput
        }
        var bodyLTRValue: [String: Any] = [
            "TextList": textsLTRValue,
            "TargetLanguage": targetCodeLTR
        ]
        if let sourceCodeLTR {
            bodyLTRValue["SourceLanguage"] = sourceCodeLTR
        }
        let requestBodyLTRValue: [String: Any] = [
            "addr": "https://translate.volcengineapi.com",
            "path": "/",
            "service": "translate",
            "region": "cn-north-1",
            "action": "TranslateText",
            "version": "2020-06-01",
            "method": "POST",
            "contentType": "application/json",
            "bodyJson": bodyLTRValue
        ]
        guard let urlLTRValue = URL(string: "\(AppLTRConfiguration.serviceLTRBaseURL)/huoshan/common/request") else {
            throw AppLTRError.serverLTRFailure
        }
        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 30
        requestLTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTRValue.httpBody = try JSONSerialization.data(withJSONObject: requestBodyLTRValue)

        let rawDataLTRValue: Data
        let responseLTRValue: URLResponse
        do {
            (rawDataLTRValue, responseLTRValue) = try await sessionLTRValue.data(for: requestLTRValue)
        } catch let errorLTRValue as URLError {
            throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
        } catch {
            throw AppLTRError.networkLTRUnavailable
        }
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse,
              (200..<300).contains(httpLTRValue.statusCode),
              let rawLTRString = String(data: rawDataLTRValue, encoding: .utf8) else {
            throw AppLTRError.serverLTRFailure
        }
        let trimmedLTRString = rawLTRString.trimmingCharacters(in: .whitespacesAndNewlines)
        let decodedLTRData: Data
        if let base64LTRData = Data(base64Encoded: trimmedLTRString, options: .ignoreUnknownCharacters) {
            decodedLTRData = base64LTRData
        } else if let jsonLTRData = trimmedLTRString.data(using: .utf8) {
            decodedLTRData = jsonLTRData
        } else {
            throw AppLTRError.parseLTRFailure
        }
        let envelopeLTRValue: VolcanoResponseLTR
        do {
            envelopeLTRValue = try JSONDecoder().decode(VolcanoResponseLTR.self, from: decodedLTRData)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard envelopeLTRValue.code == 0,
              let dataLTRValue = envelopeLTRValue.data,
              !dataLTRValue.translationListLTR.isEmpty else {
            throw AppLTRError.serverLTRFailure
        }
        let translationsLTRValue = dataLTRValue.translationListLTR.map { $0.translationLTR }
        guard translationsLTRValue.count == textsLTRValue.count,
              translationsLTRValue.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            throw AppLTRError.emptyLTRTranslation
        }
        let detectedLTRValue = dataLTRValue.translationListLTR.first?.detectedSourceLanguageLTR
        return (translationsLTRValue, detectedLTRValue)
    }
}

private struct VolcanoResponseLTR: Decodable {
    let code: Int
    let msg: String?
    let data: VolcanoDataLTR?
}

private struct VolcanoDataLTR: Decodable {
    let translationListLTR: [VolcanoTranslationLTR]

    private enum CodingKeys: String, CodingKey {
        case translationListLTR = "TranslationList"
    }
}

private struct VolcanoTranslationLTR: Decodable {
    let translationLTR: String
    let detectedSourceLanguageLTR: String?

    private enum CodingKeys: String, CodingKey {
        case translationLTR = "Translation"
        case detectedSourceLanguageLTR = "DetectedSourceLanguage"
    }
}

actor AIMultiModelLTRClient {
    private let sessionLTRValue: URLSession

    init() {
        let configurationLTRValue = URLSessionConfiguration.default
        configurationLTRValue.timeoutIntervalForRequest = 40
        self.sessionLTRValue = URLSession(configuration: configurationLTRValue)
    }

    func translateLTR(
        textLTRValue: String,
        sourceLTRCode: String,
        targetLTRCode: String,
        modelLTRValue: TranslationLTRModel
    ) async throws -> (translation: String, detectedSourceLTR: String?) {
        guard !textLTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppLTRError.invalidLTRInput
        }
        guard modelLTRValue != .volcanoLTR else {
            throw AppLTRError.unsupportedLTROperation
        }
        let targetCodeLTR = mappedLTRCode(targetLTRCode)
        let sourceCodeLTR = sourceLTRCode == "auto" ? "auto" : mappedLTRCode(sourceLTRCode)
        guard targetCodeLTR != "auto" else {
            throw AppLTRError.languageLTRUnavailable
        }
        let guidLTRValue = AppLTRConfiguration.stableGUIDLTR
        let tsLTRValue = Int(Date().timeIntervalSince1970)
        let processedLTRValue = textLTRValue
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
        let encodedTargetLTRValue = targetCodeLTR.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? targetCodeLTR
        let signLTRValue = MD5LTR.hashLTR("\(guidLTRValue)\(tsLTRValue)\(encodedTargetLTRValue)\(processedLTRValue)O6CaXkLB")
        guard var componentsLTRValue = URLComponents(string: "\(AppLTRConfiguration.serviceLTRBaseURL)/ai/trans") else {
            throw AppLTRError.serverLTRFailure
        }
        componentsLTRValue.queryItems = [
            URLQueryItem(name: "guid", value: guidLTRValue),
            URLQueryItem(name: "ts", value: String(tsLTRValue)),
            URLQueryItem(name: "bid", value: AppLTRConfiguration.appLTRIdentifier),
            URLQueryItem(name: "version", value: AppLTRConfiguration.appLTRVersion),
            URLQueryItem(name: "from", value: sourceCodeLTR),
            URLQueryItem(name: "to", value: targetCodeLTR),
            URLQueryItem(name: "word", value: textLTRValue),
            URLQueryItem(name: "locale", value: Locale.current.identifier),
            URLQueryItem(name: "systemVer", value: AppLTRConfiguration.systemLTRVersion),
            URLQueryItem(name: "device_lang", value: sourceCodeLTR),
            URLQueryItem(name: "lang", value: targetCodeLTR),
            URLQueryItem(name: "sign", value: signLTRValue),
            URLQueryItem(name: "model", value: modelLTRValue.rawValue)
        ]
        guard let urlLTRValue = componentsLTRValue.url else {
            throw AppLTRError.serverLTRFailure
        }
        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 40
        requestLTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTRValue.httpBody = textLTRValue.data(using: .utf8)

        let dataLTRValue: Data
        let responseLTRValue: URLResponse
        do {
            (dataLTRValue, responseLTRValue) = try await sessionLTRValue.data(for: requestLTRValue)
        } catch let errorLTRValue as URLError {
            throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
        } catch {
            throw AppLTRError.networkLTRUnavailable
        }
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse,
              (200..<300).contains(httpLTRValue.statusCode) else {
            throw AppLTRError.serverLTRFailure
        }
        let envelopeLTRValue: AIMultiModelResponseLTR
        do {
            envelopeLTRValue = try JSONDecoder().decode(AIMultiModelResponseLTR.self, from: dataLTRValue)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard envelopeLTRValue.code == 0,
              let resultLTRValue = envelopeLTRValue.data?.resultLTRValue,
              !resultLTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppLTRError.emptyLTRTranslation
        }
        return (resultLTRValue, sourceLTRCode == "auto" ? nil : sourceLTRCode)
    }

    private func mappedLTRCode(_ code: String) -> String {
        switch code {
        case "zh-Hant": return "zh-Hant-tw"
        case "nb": return "no"
        default: return code
        }
    }
}

private struct AIMultiModelResponseLTR: Decodable {
    let code: Int
    let data: AIMultiModelDataLTR?
    let msg: String?
}

private struct AIMultiModelDataLTR: Decodable {
    let resultLTRValue: String?

    private enum CodingKeys: String, CodingKey {
        case resultLTRValue = "result"
    }
}
