// Architecture: MicrokernelModules
// Layer: Domain

import Foundation

enum AppLTRError: Error, LocalizedError, Sendable {
    case emptyLTRTitle
    case duplicateLTRID
    case notLTRFound
    case conflictLTRValue
    case corruptLTRData
    case operationLTRBusy
    case invalidLTRInput
    case languageLTRUnavailable
    case languageLTRNotDetected
    case emptyLTRTranslation
    case networkLTRUnavailable
    case timeoutLTRRequest
    case serverLTRFailure
    case parseLTRFailure
    case quotaLTRExhausted
    case permissionLTRDenied
    case unsupportedLTROperation
    case offlineLTRError(String)

    var errorDescription: String? {
        switch self {
        case .emptyLTRTitle:
            return String(localized: "请填写内容")
        case .duplicateLTRID:
            return String(localized: "数据标识重复")
        case .notLTRFound:
            return String(localized: "记录已不存在")
        case .conflictLTRValue:
            return String(localized: "数据已更新，请刷新后重试")
        case .corruptLTRData:
            return String(localized: "无法读取保存的数据")
        case .operationLTRBusy:
            return String(localized: "操作进行中，请稍后重试")
        case .invalidLTRInput:
            return String(localized: "请输入需要翻译的内容")
        case .languageLTRUnavailable:
            return String(localized: "当前语言暂不支持")
        case .languageLTRNotDetected:
            return String(localized: "无法识别源语言，请手动选择")
        case .emptyLTRTranslation:
            return String(localized: "翻译结果为空，请重试")
        case .networkLTRUnavailable:
            return String(localized: "网络不可用，请检查网络连接")
        case .timeoutLTRRequest:
            return String(localized: "请求超时，请重试")
        case .serverLTRFailure:
            return String(localized: "服务暂时不可用，请稍后重试")
        case .parseLTRFailure:
            return String(localized: "返回数据无法解析")
        case .quotaLTRExhausted:
            return String(localized: "今日免费次数已用完，开通会员后可无限使用")
        case .permissionLTRDenied:
            return String(localized: "权限未开启，请在系统设置中允许访问")
        case .unsupportedLTROperation:
            return String(localized: "当前操作暂不支持")
        case .offlineLTRError(let message):
            return message
        }
    }
}
