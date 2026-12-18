// Architecture: MicrokernelModules
// Layer: Data

import Foundation
import UIKit

actor BaiduLTRClient {
    private let sessionLTRValue: URLSession

    init() {
        let configurationLTRValue = URLSessionConfiguration.default
        configurationLTRValue.timeoutIntervalForRequest = 60
        configurationLTRValue.timeoutIntervalForResource = 120
        self.sessionLTRValue = URLSession(configuration: configurationLTRValue)
    }

    func translateImageLTR(
        imageDataLTRValue: Data,
        targetLTRCode: String
    ) async throws -> CameraTranslationLTRResult {
        guard !imageDataLTRValue.isEmpty, imageDataLTRValue.count <= 4 * 1024 * 1024 else {
            throw AppLTRError.invalidLTRInput
        }
        guard let targetCodeLTR = LanguageLTRCatalog.baiduCodeLTR(targetLTRCode) else {
            throw AppLTRError.languageLTRUnavailable
        }
        guard let imageLTRValue = UIImage(data: imageDataLTRValue),
              let cgImageLTRValue = imageLTRValue.cgImage else {
            throw AppLTRError.invalidLTRInput
        }
        let widthLTRValue = cgImageLTRValue.width
        let heightLTRValue = cgImageLTRValue.height
        let shortEdgeLTRValue = min(widthLTRValue, heightLTRValue)
        let longEdgeLTRValue = max(widthLTRValue, heightLTRValue)
        guard shortEdgeLTRValue >= 30,
              longEdgeLTRValue <= 4096,
              shortEdgeLTRValue > 0,
              Double(longEdgeLTRValue) / Double(shortEdgeLTRValue) <= 3.0 else {
            throw AppLTRError.offlineLTRError("图片尺寸不符合要求，请换一张图片")
        }
        let credentialsLTRValue = try await fetchCredentialsLTR()
        let saltLTRValue = String(UInt64.random(in: 1_000_000_000...9_999_999_999))
        let cuidLTRValue = "APICUID"
        let macLTRValue = "mac"
        let imageMD5LTRValue = MD5LTR.hashLTR(imageDataLTRValue)
        let signLTRValue = MD5LTR.hashLTR(
            credentialsLTRValue.appidLTR + imageMD5LTRValue + saltLTRValue
                + cuidLTRValue + macLTRValue + credentialsLTRValue.secretKeyLTR
        )
        guard var componentsLTRValue = URLComponents(string: "https://fanyi-api.baidu.com/api/trans/sdk/picture") else {
            throw AppLTRError.serverLTRFailure
        }
        componentsLTRValue.queryItems = [
            URLQueryItem(name: "from", value: "auto"),
            URLQueryItem(name: "to", value: targetCodeLTR),
            URLQueryItem(name: "appid", value: credentialsLTRValue.appidLTR),
            URLQueryItem(name: "salt", value: saltLTRValue),
            URLQueryItem(name: "cuid", value: cuidLTRValue),
            URLQueryItem(name: "mac", value: macLTRValue),
            URLQueryItem(name: "version", value: "3"),
            URLQueryItem(name: "sign", value: signLTRValue),
            URLQueryItem(name: "paste", value: "1"),
            URLQueryItem(name: "needIntervene", value: "0")
        ]
        guard let urlLTRValue = componentsLTRValue.url else { throw AppLTRError.serverLTRFailure }

        let isPNGLTRValue = imageDataLTRValue.starts(with: [0x89, 0x50, 0x4E, 0x47])
        let fileNameLTRValue = isPNGLTRValue ? "image.png" : "image.jpg"
        let mimeLTRValue = isPNGLTRValue ? "image/png" : "image/jpeg"
        let boundaryLTRValue = "Boundary-\(UUID().uuidString)"
        var bodyLTRValue = Data()
        bodyLTRValue.append(Data("--\(boundaryLTRValue)\r\n".utf8))
        bodyLTRValue.append(Data("Content-Disposition: form-data; name=\"image\"; filename=\"\(fileNameLTRValue)\"\r\n".utf8))
        bodyLTRValue.append(Data("Content-Type: \(mimeLTRValue)\r\n\r\n".utf8))
        bodyLTRValue.append(imageDataLTRValue)
        bodyLTRValue.append(Data("\r\n--\(boundaryLTRValue)--\r\n".utf8))

        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 60
        requestLTRValue.setValue("multipart/form-data; boundary=\(boundaryLTRValue)", forHTTPHeaderField: "Content-Type")
        requestLTRValue.httpBody = bodyLTRValue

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
        guard let jsonLTRValue = try? JSONSerialization.jsonObject(with: dataLTRValue) as? [String: Any] else {
            throw AppLTRError.parseLTRFailure
        }
        let errorCodeLTRValue: String
        if let stringCodeLTRValue = jsonLTRValue["error_code"] as? String {
            errorCodeLTRValue = stringCodeLTRValue
        } else if let numberCodeLTRValue = jsonLTRValue["error_code"] as? Int {
            errorCodeLTRValue = String(numberCodeLTRValue)
        } else {
            throw AppLTRError.parseLTRFailure
        }
        guard errorCodeLTRValue == "0" else {
            let messageLTRValue = jsonLTRValue["error_msg"] as? String ?? "图片翻译失败"
            throw AppLTRError.offlineLTRError(messageLTRValue)
        }
        guard let dataObjectLTRValue = jsonLTRValue["data"] as? [String: Any],
              let pasteImageLTRValue = dataObjectLTRValue["pasteImg"] as? String,
              !pasteImageLTRValue.isEmpty else {
            throw AppLTRError.emptyLTRTranslation
        }
        let sourceTextLTRValue = dataObjectLTRValue["sumSrc"] as? String ?? ""
        let translatedTextLTRValue = dataObjectLTRValue["sumDst"] as? String ?? ""
        guard !translatedTextLTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppLTRError.emptyLTRTranslation
        }
        let blocksLTRValue = parseBlocksLTR(dataObjectLTRValue["content"])
        return CameraTranslationLTRResult(
            cameraLTRSourceText: sourceTextLTRValue,
            cameraLTRTranslatedText: translatedTextLTRValue,
            cameraLTRDetectedSourceCode: dataObjectLTRValue["from"] as? String ?? "",
            cameraLTRPasteImageBase64: pasteImageLTRValue,
            cameraLTRBlocks: blocksLTRValue,
            cameraLTRImagePixelSize: CGSize(width: widthLTRValue, height: heightLTRValue)
        )
    }

    private func parseBlocksLTR(_ contentLTRValue: Any?) -> [CameraBlockLTR] {
        guard let contentArrayLTR = contentLTRValue as? [[String: Any]] else { return [] }
        return contentArrayLTR.compactMap { itemLTR in
            guard let translatedLTR = itemLTR["dst"] as? String,
                  !translatedLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return nil
            }
            let pointsLTR = parsePointsLTR(itemLTR["points"])
            guard pointsLTR.count >= 4 else { return nil }
            return CameraBlockLTR(
                blockLTRSourceText: itemLTR["src"] as? String ?? "",
                blockLTRTranslatedText: translatedLTR,
                blockLTRPoints: Array(pointsLTR.prefix(4)),
                blockLTRLineCount: itemLTR["lineCount"] as? Int ?? 1
            )
        }
    }

    private func parsePointsLTR(_ pointsLTRValue: Any?) -> [CGPoint] {
        if let dictArrayLTR = pointsLTRValue as? [[String: Any]] {
            return dictArrayLTR.compactMap { pointLTR in
                guard let xLTR = numericLTR(pointLTR["x"]), let yLTR = numericLTR(pointLTR["y"]) else { return nil }
                return CGPoint(x: xLTR, y: yLTR)
            }
        }
        if let arrayArrayLTR = pointsLTRValue as? [[Any]] {
            return arrayArrayLTR.compactMap { pointLTR in
                guard pointLTR.count >= 2,
                      let xLTR = numericLTR(pointLTR[0]),
                      let yLTR = numericLTR(pointLTR[1]) else { return nil }
                return CGPoint(x: xLTR, y: yLTR)
            }
        }
        return []
    }

    private func numericLTR(_ valueLTR: Any?) -> CGFloat? {
        if let doubleLTR = valueLTR as? Double { return CGFloat(doubleLTR) }
        if let intLTR = valueLTR as? Int { return CGFloat(intLTR) }
        if let numberLTR = valueLTR as? NSNumber { return CGFloat(truncating: numberLTR) }
        if let stringLTR = valueLTR as? String, let doubleLTR = Double(stringLTR) { return CGFloat(doubleLTR) }
        return nil
    }

    private func fetchCredentialsLTR() async throws -> BaiduCredentialsLTR {
        let guidLTRValue = UUID().uuidString.lowercased()
        let tsLTRValue = String(Int(Date().timeIntervalSince1970))
        let bodyLTRValue: [String: String] = [
            "guid": guidLTRValue,
            "ts": tsLTRValue,
            "sign": MD5LTR.hashLTR(guidLTRValue + tsLTRValue)
        ]
        guard let urlLTRValue = URL(string: "\(AppLTRConfiguration.serviceLTRBaseURL)/baidu/security/token") else {
            throw AppLTRError.serverLTRFailure
        }
        var requestLTRValue = URLRequest(url: urlLTRValue)
        requestLTRValue.httpMethod = "POST"
        requestLTRValue.timeoutInterval = 20
        requestLTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestLTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyLTRValue)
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
              (200..<300).contains(httpLTRValue.statusCode),
              let encryptedLTRValue = String(data: dataLTRValue, encoding: .utf8) else {
            throw AppLTRError.serverLTRFailure
        }
        let clearLTRValue = try AESLTR.decryptLTRResponse(encryptedLTRValue)
        guard let clearDataLTRValue = clearLTRValue.data(using: .utf8) else {
            throw AppLTRError.parseLTRFailure
        }
        let envelopeLTRValue: BaiduKeyEnvelopeLTR
        do {
            envelopeLTRValue = try JSONDecoder().decode(BaiduKeyEnvelopeLTR.self, from: clearDataLTRValue)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard envelopeLTRValue.code == 0,
              let dataLTRValue = envelopeLTRValue.data,
              !dataLTRValue.appidLTR.isEmpty,
              !dataLTRValue.secretKeyLTR.isEmpty,
              !dataLTRValue.accessTokenLTR.isEmpty else {
            throw AppLTRError.serverLTRFailure
        }
        return BaiduCredentialsLTR(
            appidLTR: dataLTRValue.appidLTR,
            secretKeyLTR: dataLTRValue.secretKeyLTR,
            accessTokenLTR: dataLTRValue.accessTokenLTR
        )
    }
}

private struct BaiduCredentialsLTR: Sendable {
    let appidLTR: String
    let secretKeyLTR: String
    let accessTokenLTR: String
}

private struct BaiduKeyEnvelopeLTR: Decodable {
    let code: Int
    let msg: String
    let data: BaiduKeyDataLTR?
}

private struct BaiduKeyDataLTR: Decodable {
    let appidLTR: String
    let secretKeyLTR: String
    let accessTokenLTR: String

    private enum CodingKeys: String, CodingKey {
        case appidLTR = "baidu_translate_appid"
        case secretKeyLTR = "baidu_translate_secret_key"
        case accessTokenLTR = "baidu_translate_access_token"
    }
}
