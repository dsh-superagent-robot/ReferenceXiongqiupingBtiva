import Foundation
import Network
import Combine

@MainActor
final class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()

    @Published private(set) var isConnected: Bool = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.referencexqp.network")
    private let forcedOffline = ProcessInfo.processInfo.arguments.contains("-forceOffline")

    private init() {
        if forcedOffline {
            isConnected = false
            return
        }
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }
}

// MARK: - 免费额度

enum UsageFeature: String, CaseIterable {
    case chat
    case aiContext
    case writing
    case conversation
    case ar
    case translation
    case ocr

    var displayName: String {
        switch self {
        case .chat: return "AI 对话"
        case .aiContext: return "AI 语境信息"
        case .writing: return "AI 写作"
        case .conversation: return "对话翻译"
        case .ar: return "AR 翻译"
        case .translation: return "文本翻译"
        case .ocr: return "拍照识别"
        }
    }

    var limit: Int {
        switch self {
        case .chat: return 5
        case .aiContext: return 3
        case .writing: return 5
        case .conversation: return 10
        case .ar: return Int.max
        case .translation: return Int.max
        case .ocr: return 20
        }
    }

    var paywallTitle: String {
        switch self {
        case .chat: return "今日 AI 对话额度已用完"
        case .aiContext: return "今日语境信息额度已用完"
        case .writing: return "今日 AI 写作额度已用完"
        case .conversation: return "今日对话翻译额度已用完"
        case .ar: return "AR 翻译额度已用完"
        case .translation: return "翻译额度已用完"
        case .ocr: return "今日拍照识别额度已用完"
        }
    }
}

@MainActor
final class UsageLimiter: ObservableObject {
    static let shared = UsageLimiter()

    @Published private(set) var counts: [String: Int] = [:]

    private let defaults = UserDefaults.standard
    private let dayKey = "usageDayStamp"
    private let countsKey = "usageDailyCounts"

    private init() {
        refreshIfNeeded()
    }

    private var todayStamp: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    func refreshIfNeeded() {
        let storedDay = defaults.string(forKey: dayKey)
        if storedDay != todayStamp {
            defaults.set(todayStamp, forKey: dayKey)
            defaults.set([String: Int](), forKey: countsKey)
            if !counts.isEmpty { counts = [:] }
        } else {
            let stored = defaults.dictionary(forKey: countsKey) as? [String: Int] ?? [:]
            if stored != counts { counts = stored }
        }
    }

    func used(_ feature: UsageFeature) -> Int {
        refreshIfNeeded()
        return counts[feature.rawValue] ?? 0
    }

    func remaining(_ feature: UsageFeature) -> Int {
        guard feature.limit != Int.max else { return Int.max }
        return max(0, feature.limit - used(feature))
    }

    func isExhausted(_ feature: UsageFeature) -> Bool {
        guard !SubscriptionManager.shared.isPremium else { return false }
        return remaining(feature) <= 0
    }

    @discardableResult
    func consume(_ feature: UsageFeature) -> Bool {
        guard !SubscriptionManager.shared.isPremium else { return true }
        guard !isExhausted(feature) else { return false }
        var updated = counts
        updated[feature.rawValue, default: 0] += 1
        counts = updated
        defaults.set(updated, forKey: countsKey)
        return true
    }

    func reset() {
        counts = [:]
        defaults.set([String: Int](), forKey: countsKey)
    }

    func remainingText(_ feature: UsageFeature) -> String {
        guard feature.limit != Int.max else { return "不限次数" }
        return "今日剩余 \(remaining(feature)) 次"
    }
}
