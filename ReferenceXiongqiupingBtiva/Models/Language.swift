import Foundation

struct AppLanguage: Identifiable, Codable, Hashable {
    let code: String
    let name: String
    let englishName: String
    let nativeName: String
    let speechLocale: String
    let googleCode: String?
    let microsoftCode: String?
    let flag: String
    let isPopular: Bool

    var id: String { code }
    var isAuto: Bool { code == AppLanguage.autoCode }

    static let autoCode = "auto"
}

enum LanguageCatalog {
    static let auto = AppLanguage(
        code: AppLanguage.autoCode,
        name: "自动检测",
        englishName: "Detect language",
        nativeName: "Auto",
        speechLocale: "zh-CN",
        googleCode: nil,
        microsoftCode: nil,
        flag: "🌐",
        isPopular: true
    )

    static let all: [AppLanguage] = [
        auto,
        AppLanguage(code: "zh", name: "简体中文", englishName: "Chinese (Simplified)", nativeName: "简体中文", speechLocale: "zh-CN", googleCode: "zh", microsoftCode: "zh-Hans", flag: "🇨🇳", isPopular: true),
        AppLanguage(code: "zh-Hant", name: "繁体中文", englishName: "Chinese (Traditional)", nativeName: "繁體中文", speechLocale: "zh-TW", googleCode: "zh-TW", microsoftCode: "zh-Hant", flag: "🇭🇰", isPopular: false),
        AppLanguage(code: "en", name: "英语", englishName: "English", nativeName: "English", speechLocale: "en-US", googleCode: "en", microsoftCode: "en", flag: "🇺🇸", isPopular: true),
        AppLanguage(code: "es", name: "西班牙语", englishName: "Spanish", nativeName: "Español", speechLocale: "es-ES", googleCode: "es", microsoftCode: "es", flag: "🇪🇸", isPopular: true),
        AppLanguage(code: "fr", name: "法语", englishName: "French", nativeName: "Français", speechLocale: "fr-FR", googleCode: "fr", microsoftCode: "fr", flag: "🇫🇷", isPopular: true),
        AppLanguage(code: "de", name: "德语", englishName: "German", nativeName: "Deutsch", speechLocale: "de-DE", googleCode: "de", microsoftCode: "de", flag: "🇩🇪", isPopular: true),
        AppLanguage(code: "ja", name: "日语", englishName: "Japanese", nativeName: "日本語", speechLocale: "ja-JP", googleCode: "ja", microsoftCode: "ja", flag: "🇯🇵", isPopular: true),
        AppLanguage(code: "ko", name: "韩语", englishName: "Korean", nativeName: "한국어", speechLocale: "ko-KR", googleCode: "ko", microsoftCode: "ko", flag: "🇰🇷", isPopular: true),
        AppLanguage(code: "ru", name: "俄语", englishName: "Russian", nativeName: "Русский", speechLocale: "ru-RU", googleCode: "ru", microsoftCode: "ru", flag: "🇷🇺", isPopular: true),
        AppLanguage(code: "it", name: "意大利语", englishName: "Italian", nativeName: "Italiano", speechLocale: "it-IT", googleCode: "it", microsoftCode: "it", flag: "🇮🇹", isPopular: false),
        AppLanguage(code: "pt", name: "葡萄牙语", englishName: "Portuguese", nativeName: "Português", speechLocale: "pt-BR", googleCode: "pt", microsoftCode: "pt", flag: "🇧🇷", isPopular: false),
        AppLanguage(code: "ar", name: "阿拉伯语", englishName: "Arabic", nativeName: "العربية", speechLocale: "ar-SA", googleCode: "ar", microsoftCode: "ar", flag: "🇸🇦", isPopular: false),
        AppLanguage(code: "th", name: "泰语", englishName: "Thai", nativeName: "ไทย", speechLocale: "th-TH", googleCode: "th", microsoftCode: "th", flag: "🇹🇭", isPopular: false),
        AppLanguage(code: "vi", name: "越南语", englishName: "Vietnamese", nativeName: "Tiếng Việt", speechLocale: "vi-VN", googleCode: "vi", microsoftCode: "vi", flag: "🇻🇳", isPopular: false),
        AppLanguage(code: "id", name: "印度尼西亚语", englishName: "Indonesian", nativeName: "Bahasa Indonesia", speechLocale: "id-ID", googleCode: "id", microsoftCode: "id", flag: "🇮🇩", isPopular: false),
        AppLanguage(code: "tr", name: "土耳其语", englishName: "Turkish", nativeName: "Türkçe", speechLocale: "tr-TR", googleCode: "tr", microsoftCode: "tr", flag: "🇹🇷", isPopular: false),
        AppLanguage(code: "nl", name: "荷兰语", englishName: "Dutch", nativeName: "Nederlands", speechLocale: "nl-NL", googleCode: "nl", microsoftCode: "nl", flag: "🇳🇱", isPopular: false),
        AppLanguage(code: "pl", name: "波兰语", englishName: "Polish", nativeName: "Polski", speechLocale: "pl-PL", googleCode: "pl", microsoftCode: "pl", flag: "🇵🇱", isPopular: false),
        AppLanguage(code: "sv", name: "瑞典语", englishName: "Swedish", nativeName: "Svenska", speechLocale: "sv-SE", googleCode: "sv", microsoftCode: "sv", flag: "🇸🇪", isPopular: false),
        AppLanguage(code: "da", name: "丹麦语", englishName: "Danish", nativeName: "Dansk", speechLocale: "da-DK", googleCode: "da", microsoftCode: "da", flag: "🇩🇰", isPopular: false),
        AppLanguage(code: "no", name: "挪威语", englishName: "Norwegian", nativeName: "Norsk", speechLocale: "nb-NO", googleCode: "no", microsoftCode: "nb", flag: "🇳🇴", isPopular: false),
        AppLanguage(code: "fi", name: "芬兰语", englishName: "Finnish", nativeName: "Suomi", speechLocale: "fi-FI", googleCode: "fi", microsoftCode: "fi", flag: "🇫🇮", isPopular: false),
        AppLanguage(code: "hi", name: "印地语", englishName: "Hindi", nativeName: "हिन्दी", speechLocale: "hi-IN", googleCode: "hi", microsoftCode: "hi", flag: "🇮🇳", isPopular: false),
        AppLanguage(code: "bn", name: "孟加拉语", englishName: "Bengali", nativeName: "বাংলা", speechLocale: "bn-BD", googleCode: "bn", microsoftCode: "bn", flag: "🇧🇩", isPopular: false),
        AppLanguage(code: "ms", name: "马来语", englishName: "Malay", nativeName: "Bahasa Melayu", speechLocale: "ms-MY", googleCode: "ms", microsoftCode: "ms", flag: "🇲🇾", isPopular: false),
        AppLanguage(code: "tl", name: "菲律宾语", englishName: "Filipino", nativeName: "Filipino", speechLocale: "fil-PH", googleCode: "tl", microsoftCode: "fil", flag: "🇵🇭", isPopular: false),
        AppLanguage(code: "he", name: "希伯来语", englishName: "Hebrew", nativeName: "עברית", speechLocale: "he-IL", googleCode: "iw", microsoftCode: "he", flag: "🇮🇱", isPopular: false),
        AppLanguage(code: "el", name: "希腊语", englishName: "Greek", nativeName: "Ελληνικά", speechLocale: "el-GR", googleCode: "el", microsoftCode: "el", flag: "🇬🇷", isPopular: false),
        AppLanguage(code: "cs", name: "捷克语", englishName: "Czech", nativeName: "Čeština", speechLocale: "cs-CZ", googleCode: "cs", microsoftCode: "cs", flag: "🇨🇿", isPopular: false),
        AppLanguage(code: "ro", name: "罗马尼亚语", englishName: "Romanian", nativeName: "Română", speechLocale: "ro-RO", googleCode: "ro", microsoftCode: "ro", flag: "🇷🇴", isPopular: false),
        AppLanguage(code: "hu", name: "匈牙利语", englishName: "Hungarian", nativeName: "Magyar", speechLocale: "hu-HU", googleCode: "hu", microsoftCode: "hu", flag: "🇭🇺", isPopular: false),
        AppLanguage(code: "uk", name: "乌克兰语", englishName: "Ukrainian", nativeName: "Українська", speechLocale: "uk-UA", googleCode: "uk", microsoftCode: "uk", flag: "🇺🇦", isPopular: false),
        AppLanguage(code: "sw", name: "斯瓦希里语", englishName: "Swahili", nativeName: "Kiswahili", speechLocale: "sw-KE", googleCode: "sw", microsoftCode: "sw", flag: "🇰🇪", isPopular: false),
        AppLanguage(code: "fa", name: "波斯语", englishName: "Persian", nativeName: "فارسی", speechLocale: "fa-IR", googleCode: "fa", microsoftCode: "fa", flag: "🇮🇷", isPopular: false),
        AppLanguage(code: "ur", name: "乌尔都语", englishName: "Urdu", nativeName: "اردو", speechLocale: "ur-PK", googleCode: "ur", microsoftCode: "ur", flag: "🇵🇰", isPopular: false)
    ]

    static func language(for code: String) -> AppLanguage {
        if code == AppLanguage.autoCode { return auto }
        return all.first(where: { $0.code == code }) ?? all.first(where: { $0.code == "en" })!
    }

    static var translatable: [AppLanguage] {
        all.filter { !$0.isAuto }
    }

    static var popular: [AppLanguage] {
        all.filter { $0.isPopular && !$0.isAuto }
    }

    /// 可下载离线语言包的语言（本地词典引擎覆盖的语言）
    static var offlineSupported: Set<String> {
        ["zh", "zh-Hant", "en", "es", "fr", "de", "ja", "ko", "ru", "it", "pt", "ar", "th", "vi"]
    }

    static func displayPair(source: AppLanguage, target: AppLanguage) -> String {
        "\(source.name) → \(target.name)"
    }
}

// 语言识别（用于自动检测）

import NaturalLanguage

struct LanguageDetectionResult {
    let language: AppLanguage
    let confidence: Double
}

enum LanguageDetector {
    static func detect(_ text: String) -> LanguageDetectionResult? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return nil }
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(trimmed)
        let hypotheses = recognizer.languageHypotheses(withMaximum: 3)
        guard let best = hypotheses.max(by: { $0.value < $1.value }) else { return nil }
        let sorted = hypotheses.sorted { $0.value > $1.value }
        let secondValue = sorted.dropFirst().first?.value ?? 0
        guard best.value >= 0.5, best.value - secondValue >= 0.2 else { return nil }
        let mapped = mapNLLanguage(best.key.rawValue)
        return LanguageDetectionResult(language: mapped, confidence: best.value)
    }

    static func mapNLLanguage(_ raw: String) -> AppLanguage {
        let code = raw.lowercased()
        if code.hasPrefix("zh") {
            return LanguageCatalog.language(for: code.contains("hant") || code.contains("tw") ? "zh-Hant" : "zh")
        }
        let primary = String(code.split(separator: "-").first ?? Substring(code))
        return LanguageCatalog.all.first(where: { $0.code == primary }) ?? LanguageCatalog.language(for: "en")
    }
}
