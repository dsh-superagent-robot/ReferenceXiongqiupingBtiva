// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor WatchTranslationLTRService {
    private let sessionLTR = URLSession.shared

    func translateLTR(textLTRValue: String, sourceLTRCode: String, targetLTRCode: String) async throws -> String {
        let trimmedLTR = textLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTR.isEmpty else { throw NSError(domain: "WatchTranslation", code: -1) }
        guard sourceLTRCode != targetLTRCode else { throw NSError(domain: "WatchTranslation", code: -2) }
        var bodyJsonLTR: [String: Any] = [
            "TextList": [trimmedLTR],
            "TargetLanguage": targetLTRCode
        ]
        if sourceLTRCode != "auto" {
            bodyJsonLTR["SourceLanguage"] = sourceLTRCode
        }
        let requestBodyLTR: [String: Any] = [
            "addr": "https://translate.volcengineapi.com",
            "path": "/",
            "service": "translate",
            "region": "cn-north-1",
            "action": "TranslateText",
            "version": "2020-06-01",
            "method": "POST",
            "contentType": "application/json",
            "bodyJson": bodyJsonLTR
        ]
        guard let urlLTR = URL(string: "http://47.237.79.196:8089/huoshan/common/request") else {
            throw NSError(domain: "WatchTranslation", code: -3)
        }
        var requestLTR = URLRequest(url: urlLTR)
        requestLTR.httpMethod = "POST"
        requestLTR.timeoutInterval = 30
        requestLTR.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTR.httpBody = try JSONSerialization.data(withJSONObject: requestBodyLTR)
        let (dataLTR, responseLTR) = try await sessionLTR.data(for: requestLTR)
        guard let httpLTR = responseLTR as? HTTPURLResponse, (200..<300).contains(httpLTR.statusCode),
              let rawLTR = String(data: dataLTR, encoding: .utf8),
              let decodedLTR = Data(base64Encoded: rawLTR.trimmingCharacters(in: .whitespacesAndNewlines)),
              let objectLTR = try? JSONSerialization.jsonObject(with: decodedLTR) as? [String: Any],
              (objectLTR["code"] as? Int) == 0,
              let dataObjectLTR = objectLTR["data"] as? [String: Any],
              let listLTR = dataObjectLTR["TranslationList"] as? [[String: Any]],
              let firstLTR = listLTR.first,
              let translationLTR = firstLTR["Translation"] as? String,
              !translationLTR.isEmpty else {
            throw NSError(domain: "WatchTranslation", code: -4, userInfo: [NSLocalizedDescriptionKey: "翻译失败，请重试"])
        }
        return translationLTR
    }
}
