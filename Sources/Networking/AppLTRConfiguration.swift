// Architecture: MicrokernelModules
// Layer: Data

import Foundation
import UIKit
import CryptoKit
import CommonCrypto

enum AppLTRConfiguration {
    static let serverLTRHost = "47.237.79.196"
    static let serverLTRServicePort = 8089
    static let serverLTRTextPort = 8110
    static let appLTRIdentifier = "com.translator.camera.clue"
    static let appLTRDisplayName = "实时翻译"
    static let appLTRAppStoreID = "6844418490"
    static let privacyLTRURL = URL(string: "https://fuyixi.com/shishifanyi/privacy.html")!
    static let termsLTRURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    static let shareLTRURL = URL(string: "https://apps.apple.com/app/id6844418490")!

    static var serviceLTRBaseURL: String { "http://\(serverLTRHost):\(serverLTRServicePort)" }
    static var textLTRBaseURL: String { "http://\(serverLTRHost):\(serverLTRTextPort)" }

    static var appLTRVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    static var systemLTRVersion: String {
        "iOS \(UIDevice.current.systemVersion)"
    }

    static var stableGUIDLTR: String {
        let keyLTRValue = "ltrStableGUID"
        if let storedLTRValue = UserDefaults.standard.string(forKey: keyLTRValue), !storedLTRValue.isEmpty {
            return storedLTRValue
        }
        let generatedLTRValue = UUID().uuidString
        UserDefaults.standard.set(generatedLTRValue, forKey: keyLTRValue)
        return generatedLTRValue
    }
}

enum MD5LTR {
    static func hashLTR(_ textLTRValue: String) -> String {
        let digestLTRValue = Insecure.MD5.hash(data: Data(textLTRValue.utf8))
        return digestLTRValue.map { String(format: "%02x", $0) }.joined()
    }

    static func hashLTR(_ dataLTRValue: Data) -> String {
        let digestLTRValue = Insecure.MD5.hash(data: dataLTRValue)
        return digestLTRValue.map { String(format: "%02x", $0) }.joined()
    }
}

enum AESLTR {
    static func decryptLTRResponse(_ rawLTRValue: String, keyLengthLTR: Int = 32) throws -> String {
        let trimmedLTRValue = rawLTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedLTRValue.hasPrefix("{") {
            return trimmedLTRValue
        }
        guard trimmedLTRValue.count > keyLengthLTR else {
            throw AppLTRError.parseLTRFailure
        }
        let splitLTRIndex = trimmedLTRValue.index(trimmedLTRValue.startIndex, offsetBy: keyLengthLTR)
        let keyLTRString = String(trimmedLTRValue[..<splitLTRIndex])
        let cipherLTRString = String(trimmedLTRValue[splitLTRIndex...])
        let keyLTRData = Data(keyLTRString.utf8)
        guard keyLTRData.count == keyLengthLTR,
              let cipherLTRData = Data(base64Encoded: cipherLTRString, options: .ignoreUnknownCharacters),
              !cipherLTRData.isEmpty,
              cipherLTRData.count.isMultiple(of: kCCBlockSizeAES128) else {
            throw AppLTRError.parseLTRFailure
        }
        let ivLTRData = keyLTRData.prefix(kCCBlockSizeAES128)
        var outputLTRValue = [UInt8](repeating: 0, count: cipherLTRData.count + kCCBlockSizeAES128)
        var outputLengthLTR = 0
        let statusLTRValue = keyLTRData.withUnsafeBytes { keyLTRBytes in
            ivLTRData.withUnsafeBytes { ivLTRBytes in
                cipherLTRData.withUnsafeBytes { cipherLTRBytes in
                    CCCrypt(
                        CCOperation(kCCDecrypt),
                        CCAlgorithm(kCCAlgorithmAES),
                        CCOptions(kCCOptionPKCS7Padding),
                        keyLTRBytes.baseAddress,
                        keyLTRData.count,
                        ivLTRBytes.baseAddress,
                        cipherLTRBytes.baseAddress,
                        cipherLTRData.count,
                        &outputLTRValue,
                        outputLTRValue.count,
                        &outputLengthLTR
                    )
                }
            }
        }
        guard statusLTRValue == kCCSuccess,
              let resultLTRValue = String(bytes: outputLTRValue.prefix(outputLengthLTR), encoding: .utf8) else {
            throw AppLTRError.parseLTRFailure
        }
        return resultLTRValue
    }
}

struct AIConfigLTRValue: Sendable {
    let providerLTRURL: String
    let apiKeyLTR: String
    let modelLTR: String
}
