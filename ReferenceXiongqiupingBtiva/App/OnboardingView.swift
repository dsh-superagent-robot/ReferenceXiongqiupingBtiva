import SwiftUI

struct OnboardingView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var subscriptions = SubscriptionManager.shared

    @State private var page = 0
    @State private var selectedPlanID = SubscriptionManager.yearlyProductID

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                topBar
                TabView(selection: $page) {
                    welcomePage.tag(0)
                    subscriptionPage.tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                bottomControls
            }
        }
        .task {
            await subscriptions.loadProducts()
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(theme.brandGradient)
                        .frame(width: 36, height: 36)
                    Image(systemName: "character.bubble.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                Text("实时翻译")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            Spacer()
            Button("跳过") {
                finish()
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(theme.textSecondary)
            .buttonStyle(.plain)
            .accessibilityIdentifier("onboardingSkip")
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
    }

    // MARK: - 欢迎页

    private var welcomePage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .fill(theme.accent.opacity(0.12))
                        .frame(width: 170, height: 170)
                    Circle()
                        .fill(theme.brandGradient)
                        .frame(width: 116, height: 116)
                    Image(systemName: "character.bubble.fill")
                        .font(.system(size: 48, weight: .medium))
                        .foregroundColor(.white)
                }
                .padding(.top, 16)

                VStack(spacing: 8) {
                    Text("把世界翻译成\n你熟悉的语言")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                    Text("文本、相机、语音、对话与 AR，一处完成。\n本地优先，常用表达离线也能翻译。")
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }

                VStack(spacing: 10) {
                    onboardingFeature(icon: "text.alignleft", title: "文本翻译", detail: "输入、粘贴或听写，即时得到译文", tint: theme.color(.airActionBlue))
                    onboardingFeature(icon: "camera.fill", title: "拍照与 AR", detail: "对准菜单、路牌与标牌，识别并翻译", tint: theme.color(.airActionGreen))
                    onboardingFeature(icon: "bubble.left.and.bubble.right.fill", title: "语音与对话", detail: "面对面对话，双向翻译并朗读", tint: theme.color(.airActionOrange))
                    onboardingFeature(icon: "newspaper.fill", title: "双语新闻", detail: "选择频道，阅读原文与译文", tint: theme.color(.airActionPurple))
                }
                .padding(.horizontal, 4)

                AIElementsDisclaimer()
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
    }

    private func onboardingFeature(icon: String, title: String, detail: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(tint.opacity(0.12)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(theme.separator.opacity(0.35), lineWidth: 0.7)
        )
    }

    // MARK: - 订阅页

    private var subscriptionPage: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                VStack(spacing: 7) {
                    HStack(spacing: 5) {
                        Image(systemName: "crown.fill")
                        Text("会员体验")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(theme.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(theme.accent.opacity(0.10)))

                    Text(subscriptions.isPremium ? "会员权益已生效" : "解锁全部翻译能力")
                        .font(.system(size: 27, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .multilineTextAlignment(.center)
                    Text(subscriptions.isPremium ? "感谢支持，享受无限 AI 对话与高级能力。" : "3 天免费试用，随时取消。")
                        .font(.system(size: 13))
                        .foregroundColor(theme.textSecondary)
                }
                .padding(.top, 12)

                VStack(spacing: 10) {
                    onboardingBenefit(icon: "bubble.left.and.bubble.right.fill", text: "无限 AI 对话与语境信息")
                    onboardingBenefit(icon: "wand.and.stars", text: "AI 写作与高级翻译模型")
                    onboardingBenefit(icon: "arrow.down.circle.fill", text: "离线语言包，断网也能用")
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(theme.separator.opacity(0.35), lineWidth: 0.7)
                )

                if !subscriptions.isPremium {
                    VStack(spacing: 9) {
                        ForEach(SubscriptionManager.plans) { plan in
                            planRow(plan)
                        }
                    }
                }

                PrimaryActionButton(
                    title: subscriptions.isPremium ? "开始使用" : "开始 3 天免费试用",
                    icon: subscriptions.isPremium ? "checkmark" : "sparkles",
                    isLoading: subscriptions.isLoading
                ) {
                    if subscriptions.isPremium {
                        finish()
                        return
                    }
                    let plan = SubscriptionManager.plans.first(where: { $0.id == selectedPlanID }) ?? SubscriptionManager.plans[1]
                    Task {
                        let success = await subscriptions.purchase(plan: plan)
                        if success { finish() }
                    }
                }

                Text("试用结束后按所选周期续订；可随时在 App Store 设置中取消。实际价格以 App Store 结算页为准。")
                    .font(.system(size: 9))
                    .foregroundColor(theme.textTertiary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, 8)

                HStack(spacing: 18) {
                    Button("恢复购买") {
                        Task { await subscriptions.restorePurchases() }
                    }
                    Button("先继续使用") {
                        finish()
                    }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.textSecondary)
                .buttonStyle(.plain)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .alert("提示", isPresented: Binding(
            get: { subscriptions.errorMessage != nil },
            set: { if !$0 { subscriptions.errorMessage = nil } }
        )) {
            Button("知道了") { subscriptions.errorMessage = nil }
        } message: {
            Text(subscriptions.errorMessage ?? "")
        }
    }

    private func onboardingBenefit(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(theme.accent)
                .frame(width: 28)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(theme.textPrimary)
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(theme.success)
        }
    }

    private func planRow(_ plan: SubscriptionPlan) -> some View {
        let selected = selectedPlanID == plan.id
        return Button {
            selectedPlanID = plan.id
        } label: {
            HStack(spacing: 10) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(selected ? theme.accent : theme.textTertiary)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(plan.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        if let badge = plan.badge {
                            Text(badge)
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(plan.isBestValue ? theme.success : theme.accent))
                        }
                    }
                    Text(plan.subtitle)
                        .font(.system(size: 9))
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                Text(subscriptions.displayPrice(for: plan))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(theme.textPrimary)
            }
            .padding(13)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? theme.accent.opacity(0.07) : theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? theme.accent : theme.separator.opacity(0.4), lineWidth: selected ? 1.3 : 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - 底部

    private var bottomControls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<2, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? theme.accent : theme.textTertiary.opacity(0.3))
                        .frame(width: index == page ? 22 : 7, height: 7)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: page)
                }
            }
            if page == 0 {
                PrimaryActionButton(title: "继续", icon: "arrow.right") {
                    withAnimation(.easeInOut(duration: 0.3)) { page = 1 }
                }
                .accessibilityIdentifier("onboardingContinue")
            } else {
                Button("先继续使用") {
                    finish()
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(theme.textSecondary)
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    private func finish() {
        settings.hasCompletedOnboarding = true
        settings.hasSeenWelcomePaywall = true
    }
}
