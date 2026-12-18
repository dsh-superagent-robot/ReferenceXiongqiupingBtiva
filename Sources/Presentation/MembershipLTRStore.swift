// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation

@MainActor
final class MembershipLTRStore: ObservableObject {
    @Published private(set) var isProLTR: Bool
    @Published var errorMessageLTR: String?
    @Published private(set) var isPaywallPresentedLTR = false
    @Published private(set) var paywallSourceLTR = "settings"
    @Published private(set) var pendingFeatureLTR: QuotaLTRFeature?

    private var pendingActionLTR: (@MainActor () -> Void)?
    private var resumeOnDismissLTR = false
    private var didResumeLTR = false
    private let defaultsLTRValue: UserDefaults
    private let usageDateKeyLTR = "ltrUsageDate"
    private let usageKeyPrefixLTR = "ltrUsage_"

    init(defaultsLTRValue: UserDefaults = .standard) {
        self.defaultsLTRValue = defaultsLTRValue
        self.isProLTR = defaultsLTRValue.bool(forKey: "ltrIsPro")
        resetUsageIfNeededLTR()
    }

    func syncProLTR(_ valueLTR: Bool) {
        isProLTR = valueLTR
    }

    func refreshFromSubscriptionLTR(_ subscriptionLTRValue: SubscriptionLTRStore) {
        isProLTR = subscriptionLTRValue.isProLTR
    }

    func remainingLTR(_ featureLTRValue: QuotaLTRFeature) -> Int {
        if isProLTR { return Int.max }
        resetUsageIfNeededLTR()
        let usedLTRValue = defaultsLTRValue.integer(forKey: usageKeyPrefixLTR + featureLTRValue.rawValue)
        return max(0, featureLTRValue.quotaLTRDailyLimit - usedLTRValue)
    }

    func canUseLTR(_ featureLTRValue: QuotaLTRFeature) -> Bool {
        isProLTR || remainingLTR(featureLTRValue) > 0
    }

    @discardableResult
    func consumeLTR(_ featureLTRValue: QuotaLTRFeature) -> Bool {
        if isProLTR { return true }
        resetUsageIfNeededLTR()
        let keyLTRValue = usageKeyPrefixLTR + featureLTRValue.rawValue
        let usedLTRValue = defaultsLTRValue.integer(forKey: keyLTRValue)
        guard usedLTRValue < featureLTRValue.quotaLTRDailyLimit else { return false }
        defaultsLTRValue.set(usedLTRValue + 1, forKey: keyLTRValue)
        return true
    }

    func requestAccessLTR(
        featureLTRValue: QuotaLTRFeature,
        sourceLTRValue: String,
        actionLTR: @escaping @MainActor () -> Void
    ) {
        if isProLTR {
            actionLTR()
            return
        }
        guard consumeLTR(featureLTRValue) else {
            pendingActionLTR = actionLTR
            pendingFeatureLTR = featureLTRValue
            didResumeLTR = false
            resumeOnDismissLTR = false
            paywallSourceLTR = sourceLTRValue
            isPaywallPresentedLTR = true
            return
        }
        actionLTR()
    }

    func requestEntitlementLTR(
        sourceLTRValue: String,
        actionLTR: @escaping @MainActor () -> Void
    ) {
        if isProLTR {
            actionLTR()
            return
        }
        pendingActionLTR = actionLTR
        pendingFeatureLTR = nil
        didResumeLTR = false
        resumeOnDismissLTR = false
        paywallSourceLTR = sourceLTRValue
        isPaywallPresentedLTR = true
    }

    func presentPaywallLTR(sourceLTRValue: String) {
        paywallSourceLTR = sourceLTRValue
        pendingActionLTR = nil
        pendingFeatureLTR = nil
        didResumeLTR = false
        resumeOnDismissLTR = false
        isPaywallPresentedLTR = true
    }

    func markPurchaseSucceededLTR() {
        isProLTR = true
        resumeOnDismissLTR = true
    }

    func dismissPaywallLTR() {
        isPaywallPresentedLTR = false
        if !resumeOnDismissLTR {
            pendingActionLTR = nil
            pendingFeatureLTR = nil
        }
    }

    func paywallDidDismissLTR() {
        guard resumeOnDismissLTR, !didResumeLTR else {
            resumeOnDismissLTR = false
            return
        }
        didResumeLTR = true
        resumeOnDismissLTR = false
        let actionLTRValue = pendingActionLTR
        pendingActionLTR = nil
        pendingFeatureLTR = nil
        actionLTRValue?()
    }

    func clearPendingLTR() {
        pendingActionLTR = nil
        pendingFeatureLTR = nil
        resumeOnDismissLTR = false
        didResumeLTR = false
    }

    private func resetUsageIfNeededLTR() {
        let formatterLTRValue = DateFormatter()
        formatterLTRValue.dateFormat = "yyyy-MM-dd"
        formatterLTRValue.locale = Locale(identifier: "zh_CN")
        let todayLTRValue = formatterLTRValue.string(from: Date())
        if defaultsLTRValue.string(forKey: usageDateKeyLTR) != todayLTRValue {
            defaultsLTRValue.set(todayLTRValue, forKey: usageDateKeyLTR)
            for featureLTRValue in QuotaLTRFeature.allCases {
                defaultsLTRValue.removeObject(forKey: usageKeyPrefixLTR + featureLTRValue.rawValue)
            }
        }
    }
}
