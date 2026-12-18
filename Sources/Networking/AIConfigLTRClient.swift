// Architecture: MicrokernelModules
// Layer: Data

import Foundation

actor AIConfigLTRClient {
    private var cachedLTRValue: (configLTRValue: AIConfigLTRValue, expiresLTRAt: Date)?

    func loadConfigLTR(typeLTRValue: String = "deepseek") async throws -> AIConfigLTRValue {
        if let cachedLTRValue, cachedLTRValue.expiresLTRAt > Date() {
            return cachedLTRValue.configLTRValue
        }
        let guidLTRValue = AppLTRConfiguration.stableGUIDLTR
        let tsLTRValue = String(Int(Date().timeIntervalSince1970))
        let signLTRValue = MD5LTR.hashLTR(guidLTRValue + tsLTRValue)
        let bodyLTRValue: [String: String] = [
            "guid": guidLTRValue,
            "ts": tsLTRValue,
            "sign": signLTRValue
        ]
        guard let urlLTRValue = URL(string: "\(AppLTRConfiguration.serviceLTRBaseURL)/common/security/third-party/config/\(typeLTRValue)") else {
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
            (dataLTRValue, responseLTRValue) = try await URLSession.shared.data(for: requestLTRValue)
        } catch let errorLTRValue as URLError {
            throw errorLTRValue.code == .timedOut ? AppLTRError.timeoutLTRRequest : AppLTRError.networkLTRUnavailable
        } catch {
            throw AppLTRError.networkLTRUnavailable
        }
        guard let httpLTRValue = responseLTRValue as? HTTPURLResponse,
              (200..<300).contains(httpLTRValue.statusCode),
              let rawLTRValue = String(data: dataLTRValue, encoding: .utf8) else {
            throw AppLTRError.serverLTRFailure
        }
        let clearLTRValue: String
        do {
            clearLTRValue = try AESLTR.decryptLTRResponse(rawLTRValue, keyLengthLTR: 32)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard let clearDataLTRValue = clearLTRValue.data(using: .utf8) else {
            throw AppLTRError.parseLTRFailure
        }
        let envelopeLTRValue: AIConfigEnvelope
        do {
            envelopeLTRValue = try JSONDecoder().decode(AIConfigEnvelope.self, from: clearDataLTRValue)
        } catch {
            throw AppLTRError.parseLTRFailure
        }
        guard envelopeLTRValue.code == 0,
              let dataLTRValue = envelopeLTRValue.data,
              !dataLTRValue.providerLTRURL.isEmpty,
              !dataLTRValue.apiKeyLTR.isEmpty,
              !dataLTRValue.modelLTR.isEmpty else {
            throw AppLTRError.serverLTRFailure
        }
        let configLTRValue = AIConfigLTRValue(
            providerLTRURL: dataLTRValue.providerLTRURL,
            apiKeyLTR: dataLTRValue.apiKeyLTR,
            modelLTR: dataLTRValue.modelLTR
        )
        cachedLTRValue = (configLTRValue, Date().addingTimeInterval(600))
        return configLTRValue
    }
}

private struct AIConfigEnvelope: Decodable {
    let code: Int
    let msg: String
    let data: AIConfigData?

    private enum CodingKeys: String, CodingKey {
        case code, msg, data
    }
}

private struct AIConfigData: Decodable {
    let providerLTRURL: String
    let apiKeyLTR: String
    let modelLTR: String

    private enum CodingKeys: String, CodingKey {
        case providerLTRURL = "thirty_party_provider"
        case apiKeyLTR = "thirty_party_api_key"
        case modelLTR = "thirty_party_default_model"
    }
}
