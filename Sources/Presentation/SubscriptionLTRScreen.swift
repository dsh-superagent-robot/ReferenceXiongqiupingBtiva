// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import StoreKit

struct SubscriptionLTRScreen: View {
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    let sourceLTR: String
    let showsCloseLTR: Bool
    let onCloseLTR: () -> Void
    let onPurchasedLTR: () -> Void

    var body: some View {
        ZStack {
            LTRBackgroundView()
            SubscriptionLTRContent(
                sourceLTR: sourceLTR,
                showsCloseLTR: showsCloseLTR,
                onCloseLTR: onCloseLTR,
                onPurchasedLTR: onPurchasedLTR
            )
        }
        .interactiveDismissDisabled()
        .task {
            if subscriptionLTR.productsLTR.isEmpty {
                await subscriptionLTR.loadLTR()
            }
        }
    }
}

struct SubscriptionLTRContent: View {
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    @Environment(\.dynamicTypeSize) private var dynamicTypeSizeLTR

    let sourceLTR: String
    var showsCloseLTR: Bool
    var showsOnboardingIndicatorLTR: Bool = false
    var onboardingPageLTR: Int = 2
    let onCloseLTR: () -> Void
    let onPurchasedLTR: () -> Void

    @State private var selectedPlanIDLTR = "com.translator.camera.clue.year.qp"
    @State private var alertMessageLTR: String?

    private var selectedPlanLTR: SubscriptionPlanLTR {
        subscriptionLTR.yearlyPlanLTR.id == selectedPlanIDLTR ? subscriptionLTR.yearlyPlanLTR : subscriptionLTR.weeklyPlanLTR
    }

    var body: some View {
        GeometryReader { geoLTR in
            Group {
                if dynamicTypeSizeLTR.isAccessibilitySize {
                    ScrollView {
                        contentLTR(heightLTR: geoLTR.size.height)
                    }
                } else {
                    contentLTR(heightLTR: geoLTR.size.height)
                }
            }
            .frame(width: geoLTR.size.width, height: geoLTR.size.height)
        }
        .alert("提示", isPresented: Binding(
            get: { alertMessageLTR != nil },
            set: { if !$0 { alertMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(alertMessageLTR ?? "")
        }
    }

    private func contentLTR(heightLTR: CGFloat) -> some View {
        let compactLTR = heightLTR < 700
        let spacingLTR: CGFloat = compactLTR ? 8 : 12
        let visualHeightLTR = max(88, min(compactLTR ? 128 : 172, heightLTR * 0.21))
        return VStack(spacing: spacingLTR) {
            topBarLTR
            if showsOnboardingIndicatorLTR {
                OnboardingPageIndicatorLTR(currentLTR: onboardingPageLTR, totalLTR: 3)
                    .padding(.bottom, 2)
            }
            heroVisualLTR(heightLTR: visualHeightLTR)
            VStack(spacing: 4) {
                Text(membershipLTR.isProLTR ? "会员已开通" : "解锁无限翻译")
                    .font(.system(size: compactLTR ? 22 : 26, weight: .bold))
                    .foregroundStyle(.primary)
                Text("实时翻译会员，顺畅连接每一种语言")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            benefitsLTR(compactLTR: compactLTR)
            plansLTR(compactLTR: compactLTR)
            LTRPrimaryButton(
                titleLTR: membershipLTR.isProLTR ? "已开通会员" : "立即订阅",
                symbolLTR: membershipLTR.isProLTR ? "checkmark.circle.fill" : "crown.fill",
                isLoadingLTR: subscriptionLTR.isPurchasingLTR,
                isEnabledLTR: !membershipLTR.isProLTR,
                actionLTR: purchaseLTR
            )
            footerLTR
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private var topBarLTR: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("实时翻译会员")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                Text("一次订阅，解锁全部 AI 能力")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if showsCloseLTR {
                Button {
                    onCloseLTR()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭")
            }
        }
        .frame(height: 44)
    }

    private func heroVisualLTR(heightLTR: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                            themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle().fill(.white.opacity(0.14)).frame(width: heightLTR * 0.9, height: heightLTR * 0.9).offset(x: 80, y: -heightLTR * 0.3)
            Circle().fill(.white.opacity(0.1)).frame(width: heightLTR * 0.5, height: heightLTR * 0.5).offset(x: -120, y: heightLTR * 0.34)
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.white.opacity(0.18))
                    Image(systemName: "globe")
                        .font(.system(size: min(58, heightLTR * 0.42), weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: min(104, heightLTR * 0.72), height: min(104, heightLTR * 0.72))
                VStack(alignment: .leading, spacing: 7) {
                    visualChipLTR("你好", "Hello")
                    visualChipLTR("谢谢", "Gracias")
                    visualChipLTR("こんにちは", "Hi")
                }
            }
            .padding(.horizontal, 18)
        }
        .frame(height: heightLTR)
        .shadow(color: themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.22), radius: 20, y: 10)
    }

    private func visualChipLTR(_ leftLTR: String, _ rightLTR: String) -> some View {
        HStack(spacing: 5) {
            Text(leftLTR).font(.system(size: 11, weight: .semibold))
            Image(systemName: "arrow.right").font(.system(size: 8, weight: .bold))
            Text(rightLTR).font(.system(size: 11, weight: .bold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.white.opacity(0.18), in: Capsule())
    }

    private func benefitsLTR(compactLTR: Bool) -> some View {
        VStack(alignment: .leading, spacing: compactLTR ? 5 : 7) {
            benefitRowLTR("无限 AI 译文、语境信息与音译")
            benefitRowLTR("无限 AI 对话与写作工具")
            benefitRowLTR("实时画面翻译与每日更高额度")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, compactLTR ? 9 : 11)
        .ltrGlassCard(cornerLTR: 18)
    }

    private func benefitRowLTR(_ titleLTR: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrStatusSuccess, schemeLTRValue: colorSchemeLTR))
            Text(titleLTR)
                .font(.system(size: 13, weight: .medium))
            Spacer(minLength: 0)
        }
    }

    private func plansLTR(compactLTR: Bool) -> some View {
        HStack(spacing: 10) {
            planCardLTR(subscriptionLTR.weeklyPlanLTR, compactLTR: compactLTR)
            planCardLTR(subscriptionLTR.yearlyPlanLTR, compactLTR: compactLTR)
        }
    }

    private func planCardLTR(_ planLTR: SubscriptionPlanLTR, compactLTR: Bool) -> some View {
        let selectedLTR = planLTR.id == selectedPlanIDLTR
        return Button {
            selectedPlanIDLTR = planLTR.id
        } label: {
            VStack(alignment: .leading, spacing: compactLTR ? 3 : 5) {
                HStack {
                    Text(planLTR.titleLTR)
                        .font(.system(size: 13, weight: .semibold))
                    Spacer()
                    if let badgeLTR = planLTR.badgeLTR {
                        Text(badgeLTR)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR), in: Capsule())
                    }
                }
                Text(planLTR.priceLTR)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(planLTR.periodLTR)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text(planLTR.subtitleLTR)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(selectedLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(compactLTR ? 10 : 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(themeLTR.colorLTR(.ltrBackgroundPure, schemeLTRValue: colorSchemeLTR).opacity(0.86))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selectedLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.5), lineWidth: selectedLTR ? 2 : 1)
            )
            .overlay(alignment: .topLeading) {
                if selectedLTR {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .offset(x: -5, y: -5)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var footerLTR: some View {
        VStack(spacing: 5) {
            HStack(spacing: 14) {
                Button("恢复购买") {
                    Task {
                        let restoredLTR = await subscriptionLTR.restoreLTR()
                        if restoredLTR {
                            membershipLTR.markPurchaseSucceededLTR()
                            onPurchasedLTR()
                        } else if let errorLTR = subscriptionLTR.errorMessageLTR {
                            alertMessageLTR = errorLTR
                        }
                    }
                }
                Link("服务条款", destination: AppLTRConfiguration.termsLTRURL)
                Link("隐私政策", destination: AppLTRConfiguration.privacyLTRURL)
            }
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            Text("订阅会自动续订，可随时在系统设置中取消。")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func purchaseLTR() {
        alertMessageLTR = nil
        Task {
            let successLTR = await subscriptionLTR.purchaseLTR(selectedPlanLTR)
            if successLTR {
                membershipLTR.markPurchaseSucceededLTR()
                onPurchasedLTR()
            } else if let errorLTR = subscriptionLTR.errorMessageLTR {
                alertMessageLTR = errorLTR
            }
        }
    }
}
