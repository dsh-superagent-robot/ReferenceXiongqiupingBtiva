import SwiftUI

struct PaywallView: View {
    let context: PaywallContext

    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var subscriptions = SubscriptionManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPlanID = SubscriptionManager.yearlyProductID
    @State private var showTerms = false
    @State private var showPrivacy = false

    private var selectedPlan: SubscriptionPlan {
        SubscriptionManager.plans.first(where: { $0.id == selectedPlanID }) ?? SubscriptionManager.plans[1]
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    topBar
                    hero
                    if subscriptions.isPremium {
                        memberActiveCard
                    } else {
                        benefits
                        plans
                        purchaseSection
                        footerLinks
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .alert("提示", isPresented: Binding(
            get: { subscriptions.errorMessage != nil },
            set: { if !$0 { subscriptions.errorMessage = nil } }
        )) {
            Button("知道了") { subscriptions.errorMessage = nil }
        } message: {
            Text(subscriptions.errorMessage ?? "")
        }
        .sheet(isPresented: $showTerms) {
            LegalTextView(title: "用户协议", content: Self.termsText)
        }
        .sheet(isPresented: $showPrivacy) {
            LegalTextView(title: "隐私政策", content: Self.privacyText)
        }
        .task {
            await subscriptions.loadProducts()
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(theme.fieldBackground))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("paywallClose")
            Spacer()
            HStack(spacing: 5) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 10, weight: .bold))
                Text("会员中心")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(theme.accent)
            .padding(.horizontal, 12)
            .frame(height: 32)
            .background(Capsule().fill(theme.accent.opacity(0.10)))
            Spacer()
        }
        .padding(.top, 8)
    }

    private var hero: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(theme.brandGradient)
                    .frame(height: 150)
                Circle().fill(Color.white.opacity(0.12)).frame(width: 150, height: 150).offset(x: 120, y: -40)
                VStack(spacing: 6) {
                    Image(systemName: subscriptions.isPremium ? "crown.fill" : "sparkles")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(.white)
                    Text(context.headline)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    if let message = context.message {
                        Text(message)
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.75))
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("会员包含")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            benefitRow(icon: "bubble.left.and.bubble.right.fill", title: "无限 AI 对话", detail: "不限次数提问、追问与翻译", tint: theme.color(.airActionBlue))
            benefitRow(icon: "text.magnifyingglass", title: "完整语境信息", detail: "词典、同义词、例句与语气分析", tint: theme.color(.airActionPurple))
            benefitRow(icon: "wand.and.stars", title: "AI 写作工具", detail: "改写语气、长度与语法", tint: theme.color(.airActionOrange))
            benefitRow(icon: "sparkles", title: "高级翻译模型", detail: "更自然、更贴合语境的译文", tint: theme.color(.airActionGreen))
            benefitRow(icon: "arrow.down.circle.fill", title: "离线语言包", detail: "下载后断网也能翻译", tint: theme.color(.airActionIndigo))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
        )
    }

    private func benefitRow(icon: String, title: String, detail: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(tint.opacity(0.12)))
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(theme.success)
        }
    }

    private var plans: some View {
        VStack(spacing: 10) {
            ForEach(SubscriptionManager.plans) { plan in
                planCard(plan)
            }
        }
    }

    private func planCard(_ plan: SubscriptionPlan) -> some View {
        let selected = selectedPlanID == plan.id
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                selectedPlanID = plan.id
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(selected ? theme.accent : theme.textTertiary)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(plan.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        if let badge = plan.badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(plan.isBestValue ? theme.color(.airActionGreen) : theme.accent))
                        }
                    }
                    Text(plan.subtitle)
                        .font(.system(size: 10))
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(subscriptions.displayPrice(for: plan))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    Text(plan.period)
                        .font(.system(size: 9))
                        .foregroundColor(theme.textTertiary)
                }
            }
            .padding(15)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(selected ? theme.accent.opacity(0.07) : theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? theme.accent : theme.separator.opacity(0.4), lineWidth: selected ? 1.4 : 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var purchaseSection: some View {
        VStack(spacing: 10) {
            PrimaryActionButton(
                title: subscriptions.isLoading ? "正在连接 App Store…" : "继续 · \(subscriptions.displayPrice(for: selectedPlan))",
                icon: "crown.fill",
                isLoading: subscriptions.isLoading
            ) {
                Task {
                    let success = await subscriptions.purchase(plan: selectedPlan)
                    if success {
                        ToastCenter.shared.show("会员已解锁，感谢支持")
                        dismiss()
                    }
                }
            }
            .accessibilityIdentifier("paywallPurchase")
            Text("订阅价格为参考价，实际价格、试用期限与续订规则以 App Store 结算页为准。")
                .font(.system(size: 9))
                .foregroundColor(theme.textTertiary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            HStack(spacing: 18) {
                Button("恢复购买") {
                    Task { await subscriptions.restorePurchases() }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.accent)
                .buttonStyle(.plain)
                Button("稍后再说") {
                    dismiss()
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.textSecondary)
                .buttonStyle(.plain)
            }
            .padding(.top, 2)
        }
    }

    private var footerLinks: some View {
        HStack(spacing: 16) {
            Button("用户协议") { showTerms = true }
            Button("隐私政策") { showPrivacy = true }
            Button("联系我们") {
                if let url = URL(string: "mailto:xiongqiuping_dev@163.com") {
                    UIApplication.shared.open(url)
                }
            }
        }
        .font(.system(size: 10))
        .foregroundColor(theme.textTertiary)
        .buttonStyle(.plain)
        .padding(.top, 6)
    }

    private var memberActiveCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 44))
                .foregroundColor(theme.success)
            Text("会员权益已生效")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            if let expiration = subscriptions.expirationDate {
                Text("有效期至 \(expiration.formatted(date: .abbreviated, time: .omitted))")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
            }
            Text("感谢支持，全部 AI 能力与高级模型已解锁。")
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
            PrimaryActionButton(title: "开始使用", icon: "checkmark") {
                dismiss()
            }
            Button("恢复购买") {
                Task { await subscriptions.restorePurchases() }
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(theme.accent)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(theme.cardBackground)
        )
        .padding(.top, 20)
    }

    static let termsText = """
    实时翻译用户协议

    1. 服务内容
    实时翻译为您提供文本、相机、语音、对话与 AR 翻译能力，以及新闻阅读和 AI 辅助功能。

    2. 订阅与自动续订
    会员订阅通过 App Store 完成。订阅会在当前周期结束前自动续订，除非您在系统设置中关闭自动续订。实际价格与试用期限以 App Store 结算页为准。

    3. 使用规范
    请勿使用本应用处理违反当地法律法规的内容。

    4. 免责声明
    机器翻译与 AI 生成内容可能存在偏差，重要信息请人工核对。

    5. 联系方式
    如有问题，请联系 xiongqiuping_dev@163.com。
    """

    static let privacyText = """
    实时翻译隐私政策

    1. 本地优先
    我们优先在设备端完成翻译与文字识别。您输入的文本、导入的图片与翻译记录默认保存在本机。

    2. 权限用途
    相机用于拍摄待翻译的图片；麦克风与语音识别用于语音翻译；相册用于导入图片。权限仅在实际使用对应功能时请求。

    3. 第三方服务
    当前版本使用设备端能力与内置词典。接入云端翻译、AI 或新闻服务时，我们会在使用前明确告知，并遵循相应服务商的隐私条款。

    4. 数据管理
    您可以在设置中清除历史记录。订阅状态由 App Store 管理。

    5. 联系我们
    隐私相关问题请联系 xiongqiuping_dev@163.com，或访问 https://fuyixi.com/shishifanyi/privacy.html。
    """
}

struct LegalTextView: View {
    @ObservedObject private var theme = ThemeManager.shared
    let title: String
    let content: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(content)
                    .font(.system(size: 14))
                    .foregroundColor(theme.textPrimary)
                    .lineSpacing(6)
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(AppBackground())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(theme.accent)
                }
            }
        }
    }
}
