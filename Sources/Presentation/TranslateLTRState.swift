// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation

enum TranslateLTRState: Equatable {
    case emptyLTR
    case writingLTR
    case translatingLTR
    case regeneratingLTR
    case translatedLTR
    case regeneratedLTR
    case overrideLTR
    case failedLTR
    case speakingLTR
    case sourceAndTargetEqualLTR
    case inconsistentLTR
    case emptyTranslationLTR
    case timeoutLTR

    var stateLTRTitle: String {
        switch self {
        case .emptyLTR: return "等待输入"
        case .writingLTR: return "正在输入"
        case .translatingLTR: return "正在翻译"
        case .regeneratingLTR: return "正在重新生成"
        case .translatedLTR: return "翻译完成"
        case .regeneratedLTR: return "已重新生成"
        case .overrideLTR: return "已写回原文"
        case .failedLTR: return "翻译失败"
        case .speakingLTR: return "正在朗读"
        case .sourceAndTargetEqualLTR: return "源语言与目标语言相同"
        case .inconsistentLTR: return "状态不一致"
        case .emptyTranslationLTR: return "译文为空"
        case .timeoutLTR: return "请求超时"
        }
    }
}

enum TranslateLTRErrorKind: String, CaseIterable {
    case networkLTR
    case parseLTR
    case noResultLTR
    case noLangInformedLTR
    case langNotAvailableLTR
    case downloadErrorLTR
    case translationErrorLTR
    case noTranslationLTR
    case languageAlreadyAvailableLTR
    case noLanguageIdentifiedLTR
    case noAPIKeyLTR
    case requestResultFailedLTR
    case malformedURLLTR
    case serializationErrorLTR
    case timeoutLTR

    var messageLTR: String {
        switch self {
        case .networkLTR: return "网络连接失败，请检查网络后重试"
        case .parseLTR: return "翻译结果解析失败，请重试"
        case .noResultLTR: return "没有获得翻译结果，请重试"
        case .noLangInformedLTR: return "请选择源语言和目标语言"
        case .langNotAvailableLTR: return "当前语言暂不支持翻译"
        case .downloadErrorLTR: return "离线语言包下载失败，请稍后重试"
        case .translationErrorLTR: return "翻译服务暂时不可用，请稍后重试"
        case .noTranslationLTR: return "译文为空，请调整内容后重试"
        case .languageAlreadyAvailableLTR: return "该语言包已经下载"
        case .noLanguageIdentifiedLTR: return "无法识别源语言，请手动选择"
        case .noAPIKeyLTR: return "翻译服务配置缺失"
        case .requestResultFailedLTR: return "请求失败，请稍后重试"
        case .malformedURLLTR: return "请求地址无效"
        case .serializationErrorLTR: return "请求数据异常"
        case .timeoutLTR: return "请求超时，请重试"
        }
    }

    static func fromLTR(_ errorLTRValue: Error) -> TranslateLTRErrorKind {
        if let appErrorLTR = errorLTRValue as? AppLTRError {
            switch appErrorLTR {
            case .networkLTRUnavailable: return .networkLTR
            case .timeoutLTRRequest: return .timeoutLTR
            case .parseLTRFailure: return .parseLTR
            case .emptyLTRTranslation: return .noTranslationLTR
            case .languageLTRUnavailable: return .langNotAvailableLTR
            case .languageLTRNotDetected: return .noLanguageIdentifiedLTR
            case .serverLTRFailure: return .requestResultFailedLTR
            case .invalidLTRInput: return .noLangInformedLTR
            case .offlineLTRError: return .translationErrorLTR
            default: return .translationErrorLTR
            }
        }
        if let urlErrorLTR = errorLTRValue as? URLError {
            switch urlErrorLTR.code {
            case .timedOut: return .timeoutLTR
            case .notConnectedToInternet, .networkConnectionLost: return .networkLTR
            default: return .networkLTR
            }
        }
        return .translationErrorLTR
    }
}
