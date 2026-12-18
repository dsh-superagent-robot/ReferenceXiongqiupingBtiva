// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct MembershipLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerLTR
                statusCardLTR
                benefitsCardLTR
                quotaCardLTR
                actionsCardLTR
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .task {
            if subscriptionLTR.productsLTR.isEmpty {
                await subscriptionLTR.loadLTR()
            }
        }
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            Button {
                navigationLTR.popLTR()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 16, weight: .bold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("返回")
            Text("会员中心")
                .font(.system(size: 22, weight: .bold))
            Spacer()
        }
    }

    private var statusCardLTR: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(.white.opacity(0.16))
                Image(systemName: membershipLTR.isProLTR ? "crown.fill" : "sparkles")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 78, height: 78)
            Text(membershipLTR.isProLTR ? "尊享会员" : "免费版")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
            Text(membershipLTR.isProLTR ? "所有 AI 能力无限使用" : "升级后解锁全部 AI 能力")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.82))
            if !membershipLTR.isProLTR {
                Button {
                    membershipLTR.presentPaywallLTR(sourceLTRValue: "membership")
                } label: {
                    HStack(spacing: 6) {
                        Text("查看会员方案")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(.white, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            LinearGradient(
                colors: [
                    themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                    themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .shadow(color: themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.25), radius: 20, y: 12)
    }

    private var benefitsCardLTR: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("会员权益")
                .font(.system(size: 17, weight: .bold))
            benefitRowLTR("无限 AI 译文与变体", "sparkles")
            benefitRowLTR("无限语境信息与音译", "text.book.closed")
            benefitRowLTR("无限 AI 对话与写作工具", "bubble.left.and.bubble.right.fill")
            benefitRowLTR("实时画面翻译与更高额度", "viewfinder.circle.fill")
            benefitRowLTR("优先体验新功能", "bolt.fill")
        }
        .padding(16)
        .ltrGlassCard(cornerLTR: 20)
    }

    private func benefitRowLTR(_ titleLTR: String, _ symbolLTR: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbolLTR)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                .frame(width: 28)
            Text(titleLTR).font(.system(size: 14))
            Spacer()
            Image(systemName: membershipLTR.isProLTR ? "checkmark" : "lock.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(membershipLTR.isProLTR ? themeLTR.colorLTR(.ltrStatusSuccess, schemeLTRValue: colorSchemeLTR) : .secondary)
        }
    }

    private var quotaCardLTR: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("今日剩余额度")
                    .font(.system(size: 17, weight: .bold))
                Spacer()
                Text(membershipLTR.isProLTR ? "无限" : "每日 0 点重置")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            ForEach(QuotaLTRFeature.allCases, id: \.self) { featureLTR in
                HStack {
                    Text(featureLTR.quotaLTRTitle)
                        .font(.system(size: 13))
                    Spacer()
                    Text(membershipLTR.isProLTR ? "无限" : "\(membershipLTR.remainingLTR(featureLTR)) / \(featureLTR.quotaLTRDailyLimit)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                }
                if featureLTR != QuotaLTRFeature.allCases.last {
                    Divider().opacity(0.4)
                }
            }
        }
        .padding(16)
        .ltrGlassCard(cornerLTR: 20)
    }

    private var actionsCardLTR: some View {
        VStack(spacing: 0) {
            actionRowLTR("恢复购买", "arrow.clockwise") {
                Task {
                    let restoredLTR = await subscriptionLTR.restoreLTR()
                    membershipLTR.syncProLTR(restoredLTR)
                    if !restoredLTR, let errorLTR = subscriptionLTR.errorMessageLTR {
                        membershipLTR.errorMessageLTR = errorLTR
                    }
                }
            }
            Divider().padding(.leading, 52)
            actionRowLTR("管理订阅", "creditcard") {
                if let urlLTRValue = URL(string: "https://apps.apple.com/account/subscriptions") {
                    UIApplication.shared.open(urlLTRValue)
                }
            }
            Divider().padding(.leading, 52)
            actionRowLTR("服务条款", "doc.text") {
                UIApplication.shared.open(AppLTRConfiguration.termsLTRURL)
            }
            Divider().padding(.leading, 52)
            actionRowLTR("隐私政策", "hand.raised") {
                UIApplication.shared.open(AppLTRConfiguration.privacyLTRURL)
            }
        }
        .ltrGlassCard(cornerLTR: 20)
        .alert("提示", isPresented: Binding(
            get: { membershipLTR.errorMessageLTR != nil },
            set: { if !$0 { membershipLTR.errorMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(membershipLTR.errorMessageLTR ?? "")
        }
    }

    private func actionRowLTR(_ titleLTR: String, _ symbolLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            HStack(spacing: 12) {
                Image(systemName: symbolLTR)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .frame(width: 28)
                Text(titleLTR).font(.system(size: 15))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
