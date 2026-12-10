import Foundation

// MARK: - 翻译结果

struct TranslationOutput {
    let text: String
    let transliteration: String?
    let detectedSource: AppLanguage
    let provider: String
}

enum TranslationError: LocalizedError {
    case network
    case noResult
    case languageNotAvailable
    case sameLanguage
    case emptyTranslation
    case timeout
    case unsupportedText
    case languageNotDetected

    var errorDescription: String? {
        switch self {
        case .network: return "网络连接不可用，请检查网络后重试。"
        case .noResult: return "没有找到可用的翻译结果，试试更常见的表达。"
        case .languageNotDetected: return "未能识别源语言，请手动选择源语言后再试。"
        case .languageNotAvailable: return "当前语言暂不支持离线翻译。"
        case .sameLanguage: return "源语言与目标语言相同，无需翻译。"
        case .emptyTranslation: return "翻译结果为空，请稍后重试。"
        case .timeout: return "翻译超时，请稍后重试。"
        case .unsupportedText: return "这段内容暂时无法离线翻译，可切换更常见的表达。"
        }
    }
}

