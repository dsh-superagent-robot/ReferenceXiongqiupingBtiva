// Architecture: MicrokernelModules
// Layer: Domain

import Foundation
import NaturalLanguage

struct LanguageLTR: Identifiable, Hashable, Codable, Sendable {
    let langLTRCode: String
    let langLTRName: String
    let langLTREnglishName: String
    let langLTRFlag: String

    var id: String { langLTRCode }

    var isAutoLTR: Bool { langLTRCode == "auto" }
}

enum LanguageLTRCatalog {
    static let autoLTR = LanguageLTR(langLTRCode: "auto", langLTRName: "自动检测", langLTREnglishName: "Auto Detect", langLTRFlag: "✨")

    static let allLTR: [LanguageLTR] = [
        LanguageLTR(langLTRCode: "en", langLTRName: "英语", langLTREnglishName: "English", langLTRFlag: "🇬🇧"),
        LanguageLTR(langLTRCode: "zh", langLTRName: "中文（简体）", langLTREnglishName: "Chinese (Simplified)", langLTRFlag: "🇨🇳"),
        LanguageLTR(langLTRCode: "zh-Hant", langLTRName: "中文（繁体）", langLTREnglishName: "Chinese (Traditional)", langLTRFlag: "🇭🇰"),
        LanguageLTR(langLTRCode: "es", langLTRName: "西班牙语", langLTREnglishName: "Spanish", langLTRFlag: "🇪🇸"),
        LanguageLTR(langLTRCode: "fr", langLTRName: "法语", langLTREnglishName: "French", langLTRFlag: "🇫🇷"),
        LanguageLTR(langLTRCode: "de", langLTRName: "德语", langLTREnglishName: "German", langLTRFlag: "🇩🇪"),
        LanguageLTR(langLTRCode: "it", langLTRName: "意大利语", langLTREnglishName: "Italian", langLTRFlag: "🇮🇹"),
        LanguageLTR(langLTRCode: "pt", langLTRName: "葡萄牙语", langLTREnglishName: "Portuguese", langLTRFlag: "🇵🇹"),
        LanguageLTR(langLTRCode: "ru", langLTRName: "俄语", langLTREnglishName: "Russian", langLTRFlag: "🇷🇺"),
        LanguageLTR(langLTRCode: "ja", langLTRName: "日语", langLTREnglishName: "Japanese", langLTRFlag: "🇯🇵"),
        LanguageLTR(langLTRCode: "ko", langLTRName: "韩语", langLTREnglishName: "Korean", langLTRFlag: "🇰🇷"),
        LanguageLTR(langLTRCode: "ar", langLTRName: "阿拉伯语", langLTREnglishName: "Arabic", langLTRFlag: "🇸🇦"),
        LanguageLTR(langLTRCode: "hi", langLTRName: "印地语", langLTREnglishName: "Hindi", langLTRFlag: "🇮🇳"),
        LanguageLTR(langLTRCode: "tr", langLTRName: "土耳其语", langLTREnglishName: "Turkish", langLTRFlag: "🇹🇷"),
        LanguageLTR(langLTRCode: "pl", langLTRName: "波兰语", langLTREnglishName: "Polish", langLTRFlag: "🇵🇱"),
        LanguageLTR(langLTRCode: "nl", langLTRName: "荷兰语", langLTREnglishName: "Dutch", langLTRFlag: "🇳🇱"),
        LanguageLTR(langLTRCode: "sv", langLTRName: "瑞典语", langLTREnglishName: "Swedish", langLTRFlag: "🇸🇪"),
        LanguageLTR(langLTRCode: "da", langLTRName: "丹麦语", langLTREnglishName: "Danish", langLTRFlag: "🇩🇰"),
        LanguageLTR(langLTRCode: "nb", langLTRName: "挪威语", langLTREnglishName: "Norwegian", langLTRFlag: "🇳🇴"),
        LanguageLTR(langLTRCode: "fi", langLTRName: "芬兰语", langLTREnglishName: "Finnish", langLTRFlag: "🇫🇮"),
        LanguageLTR(langLTRCode: "el", langLTRName: "希腊语", langLTREnglishName: "Greek", langLTRFlag: "🇬🇷"),
        LanguageLTR(langLTRCode: "cs", langLTRName: "捷克语", langLTREnglishName: "Czech", langLTRFlag: "🇨🇿"),
        LanguageLTR(langLTRCode: "hu", langLTRName: "匈牙利语", langLTREnglishName: "Hungarian", langLTRFlag: "🇭🇺"),
        LanguageLTR(langLTRCode: "ro", langLTRName: "罗马尼亚语", langLTREnglishName: "Romanian", langLTRFlag: "🇷🇴"),
        LanguageLTR(langLTRCode: "th", langLTRName: "泰语", langLTREnglishName: "Thai", langLTRFlag: "🇹🇭"),
        LanguageLTR(langLTRCode: "vi", langLTRName: "越南语", langLTREnglishName: "Vietnamese", langLTRFlag: "🇻🇳"),
        LanguageLTR(langLTRCode: "id", langLTRName: "印尼语", langLTREnglishName: "Indonesian", langLTRFlag: "🇮🇩"),
        LanguageLTR(langLTRCode: "ms", langLTRName: "马来语", langLTREnglishName: "Malay", langLTRFlag: "🇲🇾"),
        LanguageLTR(langLTRCode: "uk", langLTRName: "乌克兰语", langLTREnglishName: "Ukrainian", langLTRFlag: "🇺🇦"),
        LanguageLTR(langLTRCode: "he", langLTRName: "希伯来语", langLTREnglishName: "Hebrew", langLTRFlag: "🇮🇱"),
        LanguageLTR(langLTRCode: "bg", langLTRName: "保加利亚语", langLTREnglishName: "Bulgarian", langLTRFlag: "🇧🇬"),
        LanguageLTR(langLTRCode: "ca", langLTRName: "加泰罗尼亚语", langLTREnglishName: "Catalan", langLTRFlag: "🏴"),
        LanguageLTR(langLTRCode: "hr", langLTRName: "克罗地亚语", langLTREnglishName: "Croatian", langLTRFlag: "🇭🇷"),
        LanguageLTR(langLTRCode: "sk", langLTRName: "斯洛伐克语", langLTREnglishName: "Slovak", langLTRFlag: "🇸🇰"),
        LanguageLTR(langLTRCode: "sl", langLTRName: "斯洛文尼亚语", langLTREnglishName: "Slovenian", langLTRFlag: "🇸🇮"),
        LanguageLTR(langLTRCode: "ta", langLTRName: "泰米尔语", langLTREnglishName: "Tamil", langLTRFlag: "🇮🇳")
    ]

    static let englishLTR = allLTR.first { $0.langLTRCode == "en" } ?? allLTR[0]
    static let spanishLTR = allLTR.first { $0.langLTRCode == "es" } ?? allLTR[0]
    static let chineseLTR = allLTR.first { $0.langLTRCode == "zh" } ?? allLTR[0]

    static let sourceOptionsLTR: [LanguageLTR] = [autoLTR] + allLTR
    static let targetOptionsLTR: [LanguageLTR] = allLTR

    static let baiduTargetCodesLTR: Set<String> = [
        "zh", "zh-Hant", "en", "ja", "ko", "ms", "th", "ar", "vi", "hi", "pt",
        "fr", "de", "it", "es", "ru", "nl", "da", "sv", "id", "pl", "ro", "tr", "el", "hu"
    ]

    static let baiduTargetsLTR: [LanguageLTR] = allLTR.filter { baiduTargetCodesLTR.contains($0.langLTRCode) }

    static let volcCodesLTR: Set<String> = [
        "en", "zh", "zh-Hant", "es", "fr", "de", "it", "pt", "ru", "ja", "ko",
        "ar", "hi", "tr", "pl", "nl", "sv", "da", "nb", "fi", "el", "cs",
        "hu", "ro", "th", "vi", "id", "ms", "uk", "he", "bg", "ca", "hr",
        "sk", "sl", "ta"
    ]

    static func languageLTR(_ code: String) -> LanguageLTR? {
        if code == "auto" { return autoLTR }
        return allLTR.first { $0.langLTRCode == code }
    }

    static func nameLTR(_ code: String) -> String {
        languageLTR(code)?.langLTRName ?? code
    }

    static func normalizedSourceLTR(_ code: String) -> LanguageLTR {
        if code == "auto" { return autoLTR }
        return languageLTR(code) ?? englishLTR
    }

    static func normalizedTargetLTR(_ code: String) -> LanguageLTR {
        guard let language = languageLTR(code), !language.isAutoLTR else { return spanishLTR }
        return language
    }

    static func volcCodeLTR(_ code: String) -> String? {
        guard code != "auto", volcCodesLTR.contains(code) else { return nil }
        return code
    }

    static func baiduCodeLTR(_ code: String) -> String? {
        switch code {
        case "zh-Hant": return "cht"
        case "ja": return "jp"
        case "ko": return "kor"
        case "fr": return "fra"
        case "es": return "spa"
        case "da": return "dan"
        case "ms": return "may"
        case "sv": return "swe"
        case "ro": return "rom"
        case "ar": return "ara"
        case "vi": return "vie"
        default:
            return baiduTargetCodesLTR.contains(code) ? code : nil
        }
    }

    static func mlkitTagLTR(_ code: String) -> String? {
        switch code {
        case "auto": return nil
        case "nb": return "no"
        case "zh-Hant": return "zh-Hant"
        case "he": return "he"
        default: return allLTR.contains(where: { $0.langLTRCode == code }) ? code : nil
        }
    }

    static func speechLocaleLTR(_ code: String) -> String {
        let table: [String: String] = [
            "zh": "zh-CN", "en": "en-US", "ja": "ja-JP", "ko": "ko-KR",
            "fr": "fr-FR", "de": "de-DE", "es": "es-ES", "ru": "ru-RU",
            "pt": "pt-PT", "it": "it-IT", "ar": "ar-SA", "th": "th-TH",
            "vi": "vi-VN", "da": "da-DK", "uk": "uk-UA", "hu": "hu-HU",
            "hi": "hi-IN", "id": "id-ID", "tr": "tr-TR", "he": "he-IL",
            "el": "el-GR", "nb": "nb-NO", "no": "nb-NO", "cs": "cs-CZ",
            "pl": "pl-PL", "fa": "fa-IR", "sv": "sv-SE", "ro": "ro-RO",
            "fi": "fi-FI", "nl": "nl-NL", "ms": "ms-MY", "zh-Hant": "zh-TW"
        ]
        return table[code] ?? "en-US"
    }

    static func isLatinScriptLTR(_ code: String) -> Bool {
        let nonLatin: Set<String> = ["zh", "zh-Hant", "ja", "ko", "ar", "hi", "th", "ru", "uk", "bg", "el", "he", "fa", "ta"]
        return !nonLatin.contains(code)
    }

    static func detectLTR(_ text: String) -> LanguageLTR? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let recognizerLTRValue = NLLanguageRecognizer()
        recognizerLTRValue.processString(trimmed)
        let hypothesesLTRValue = recognizerLTRValue.languageHypotheses(withMaximum: 2)
            .sorted { $0.value > $1.value }
        if let firstLTRValue = hypothesesLTRValue.first,
           firstLTRValue.value >= 0.5,
           (hypothesesLTRValue.dropFirst().first?.value ?? 0) <= firstLTRValue.value - 0.2 {
            let normalizedLTRValue: String
            switch firstLTRValue.key.rawValue {
            case "zh-Hans", "zh-CN": normalizedLTRValue = "zh"
            case "zh-Hant", "zh-TW", "zh-HK": normalizedLTRValue = "zh-Hant"
            case "no", "nb": normalizedLTRValue = "nb"
            case "iw": normalizedLTRValue = "he"
            default: normalizedLTRValue = firstLTRValue.key.rawValue
            }
            if let languageLTRValue = languageLTR(normalizedLTRValue) {
                return languageLTRValue
            }
        }
        if trimmed.range(of: "\\p{Han}", options: .regularExpression) != nil {
            if trimmed.range(of: "\\p{Hiragana}|\\p{Katakana}", options: .regularExpression) != nil {
                return languageLTR("ja")
            }
            return languageLTR("zh")
        }
        if trimmed.range(of: "\\p{Hangul}", options: .regularExpression) != nil { return languageLTR("ko") }
        if trimmed.range(of: "\\p{Arabic}", options: .regularExpression) != nil { return languageLTR("ar") }
        if trimmed.range(of: "\\p{Cyrillic}", options: .regularExpression) != nil { return languageLTR("ru") }
        if trimmed.range(of: "\\p{Thai}", options: .regularExpression) != nil { return languageLTR("th") }
        if trimmed.range(of: "\\p{Hebrew}", options: .regularExpression) != nil { return languageLTR("he") }
        if trimmed.range(of: "\\p{Greek}", options: .regularExpression) != nil { return languageLTR("el") }
        if trimmed.range(of: "\\p{Devanagari}", options: .regularExpression) != nil { return languageLTR("hi") }
        if trimmed.range(of: "\\p{Latin}", options: .regularExpression) != nil { return languageLTR("en") }
        return nil
    }
}
