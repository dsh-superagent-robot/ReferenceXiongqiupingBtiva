import Foundation
import StoreKit
import Combine

struct SubscriptionPlan: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let fallbackPrice: String
    let period: String
    let badge: String?
    let isBestValue: Bool
}

@MainActor
final class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()

    static let weeklyProductID = "com.translator.camera.clue.week.qp"
    static let yearlyProductID = "com.translator.camera.clue.year.qp"

    static let plans: [SubscriptionPlan] = [
        SubscriptionPlan(
            id: weeklyProductID,
            title: "周会员",
            subtitle: "3 天免费试用，随后按周续订",
            fallbackPrice: "US$ 7.99",
            period: "每周",
            badge: "3 天免费试用",
            isBestValue: false
        ),
        SubscriptionPlan(
            id: yearlyProductID,
            title: "年会员",
            subtitle: "一次订阅，全年无限使用",
            fallbackPrice: "US$ 39.99",
            period: "每年",
            badge: "更划算",
            isBestValue: true
        )
    ]

    @Published private(set) var products: [String: Product] = [:]
    @Published private(set) var isPremium = false
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published private(set) var expirationDate: Date?

    private var updatesTask: Task<Void, Never>?

    private init() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self.refreshEntitlements()
                }
            }
        }
        Task { await refreshEntitlements() }
    }

    deinit {
        updatesTask?.cancel()
    }

    func displayPrice(for plan: SubscriptionPlan) -> String {
        if let product = products[plan.id] {
            return product.displayPrice
        }
        return plan.fallbackPrice
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await Product.products(for: [Self.weeklyProductID, Self.yearlyProductID])
            var mapped: [String: Product] = [:]
            for product in result { mapped[product.id] = product }
            products = mapped
            if result.isEmpty {
                errorMessage = "暂时无法从 App Store 获取商品信息，已展示参考价格。"
            }
        } catch {
            errorMessage = "暂时无法连接 App Store，请稍后重试。"
        }
    }

    @discardableResult
    func purchase(plan: SubscriptionPlan) async -> Bool {
        guard let product = products[plan.id] else {
            errorMessage = "商品暂时不可用，请检查网络后重试。"
            return false
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    errorMessage = "购买校验失败，请稍后重试。"
                    return false
                }
                await transaction.finish()
                await refreshEntitlements()
                return isPremium
            case .userCancelled:
                return false
            case .pending:
                errorMessage = "购买正在等待确认，完成后将自动解锁。"
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = "购买失败：\(error.localizedDescription)"
            return false
        }
    }

    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if isPremium {
                errorMessage = nil
            } else {
                errorMessage = "没有找到可恢复的有效订阅。"
            }
        } catch {
            errorMessage = "恢复购买失败：\(error.localizedDescription)"
        }
    }

    func refreshEntitlements() async {
        var active = false
        var expiration: Date?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID == Self.weeklyProductID || transaction.productID == Self.yearlyProductID else { continue }
            if let revocation = transaction.revocationDate, revocation <= Date() { continue }
            if let expiry = transaction.expirationDate, expiry <= Date() { continue }
            active = true
            if let expiry = transaction.expirationDate {
                expiration = max(expiration ?? expiry, expiry)
            }
        }
        isPremium = active
        expirationDate = expiration
    }
}
