// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import StoreKit

struct SubscriptionPlanLTR: Identifiable {
    let id: String
    let titleLTR: String
    let priceLTR: String
    let periodLTR: String
    let subtitleLTR: String
    let badgeLTR: String?
    let productLTRValue: Product?
    let isYearlyLTR: Bool
}

@MainActor
final class SubscriptionLTRStore: ObservableObject {
    @Published private(set) var productsLTR: [Product] = []
    @Published private(set) var isProLTR: Bool
    @Published private(set) var isLoadingLTR = false
    @Published private(set) var isPurchasingLTR = false
    @Published var errorMessageLTR: String?
    @Published private(set) var purchaseSucceededLTR = false

    private let productIDsLTR = [
        "com.translator.camera.clue.week.qp",
        "com.translator.camera.clue.year.qp"
    ]
    private var updatesTaskLTR: Task<Void, Never>?
    private let defaultsLTRValue = UserDefaults.standard

    init() {
        self.isProLTR = UserDefaults.standard.bool(forKey: "ltrIsPro")
        updatesTaskLTR = Task.detached(priority: .background) { [weak self] in
            for await resultLTRValue in Transaction.updates {
                guard let self else { break }
                await self.processTransactionLTR(resultLTRValue)
            }
        }
    }

    deinit {
        updatesTaskLTR?.cancel()
    }

    var weeklyPlanLTR: SubscriptionPlanLTR {
        planLTR(forLTR: productIDsLTR[0], fallbackTitle: "周会员", fallbackPrice: "$7.99", period: "每周", subtitle: "首 3 天免费试用", badge: "灵活体验", isYearly: false)
    }

    var yearlyPlanLTR: SubscriptionPlanLTR {
        planLTR(forLTR: productIDsLTR[1], fallbackTitle: "年会员", fallbackPrice: "$39.99", period: "每年", subtitle: "平均每月仅 $3.33", badge: "最划算", isYearly: true)
    }

    private func planLTR(
        forLTR productID: String,
        fallbackTitle: String,
        fallbackPrice: String,
        period: String,
        subtitle: String,
        badge: String?,
        isYearly: Bool
    ) -> SubscriptionPlanLTR {
        let productLTRValue = productsLTR.first { $0.id == productID }
        let titleLTRValue = productLTRValue?.displayName ?? fallbackTitle
        let priceLTRValue = productLTRValue?.displayPrice ?? fallbackPrice
        return SubscriptionPlanLTR(
            id: productID,
            titleLTR: titleLTRValue,
            priceLTR: priceLTRValue,
            periodLTR: period,
            subtitleLTR: productLTRValue?.subscription?.introductoryOffer != nil ? "含免费试用" : subtitle,
            badgeLTR: badge,
            productLTRValue: productLTRValue,
            isYearlyLTR: isYearly
        )
    }

    func loadLTR() async {
        isLoadingLTR = true
        defer { isLoadingLTR = false }
        do {
            productsLTR = try await Product.products(for: productIDsLTR)
            productsLTR.sort { lhsLTR, rhsLTR in
                if lhsLTR.id == productIDsLTR[0] { return true }
                if rhsLTR.id == productIDsLTR[0] { return false }
                return lhsLTR.price < rhsLTR.price
            }
        } catch {
            errorMessageLTR = "暂时无法连接商店，请稍后重试"
        }
        await refreshEntitlementsLTR()
    }

    func purchaseLTR(_ planLTRValue: SubscriptionPlanLTR) async -> Bool {
        guard let productLTRValue = planLTRValue.productLTRValue else {
            errorMessageLTR = "商品暂时不可用，请稍后重试"
            return false
        }
        guard !isPurchasingLTR else { return false }
        isPurchasingLTR = true
        defer { isPurchasingLTR = false }
        do {
            let resultLTRValue = try await productLTRValue.purchase()
            switch resultLTRValue {
            case .success(let verificationLTRValue):
                guard case .verified(let transactionLTRValue) = verificationLTRValue else {
                    errorMessageLTR = "购买校验失败，请稍后重试"
                    return false
                }
                await transactionLTRValue.finish()
                await refreshEntitlementsLTR()
                purchaseSucceededLTR = isProLTR
                return isProLTR
            case .pending:
                errorMessageLTR = "购买正在等待确认"
                return false
            case .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessageLTR = "购买失败，请稍后重试"
            return false
        }
    }

    func restoreLTR() async -> Bool {
        guard !isPurchasingLTR else { return false }
        isPurchasingLTR = true
        defer { isPurchasingLTR = false }
        do {
            try await AppStore.sync()
            await refreshEntitlementsLTR()
            purchaseSucceededLTR = isProLTR
            if !isProLTR {
                errorMessageLTR = "没有找到可恢复的订阅"
            }
            return isProLTR
        } catch {
            errorMessageLTR = "恢复购买失败，请稍后重试"
            return false
        }
    }

    func refreshEntitlementsLTR() async {
        var activeLTR = false
        for await resultLTRValue in Transaction.currentEntitlements {
            guard case .verified(let transactionLTRValue) = resultLTRValue else { continue }
            if transactionLTRValue.revocationDate != nil { continue }
            if let expirationLTRValue = transactionLTRValue.expirationDate, expirationLTRValue < Date() { continue }
            if productIDsLTR.contains(transactionLTRValue.productID) {
                activeLTR = true
            }
        }
        isProLTR = activeLTR
        defaultsLTRValue.set(activeLTR, forKey: "ltrIsPro")
    }

    private func processTransactionLTR(_ resultLTRValue: VerificationResult<Transaction>) async {
        guard case .verified(let transactionLTRValue) = resultLTRValue else { return }
        if transactionLTRValue.revocationDate == nil {
            await transactionLTRValue.finish()
        }
        await refreshEntitlementsLTR()
    }
}
