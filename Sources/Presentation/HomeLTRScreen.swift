// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct HomeLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    private let quickActionsLTR: [(title: String, subtitle: String, symbol: String, route: AppLTRRoute, tint: LTRSemanticColor)] = [
        ("相机翻译", "拍下即可翻译", "camera.viewfinder", .cameraLTR, .ltrActionBlue),
        ("语音翻译", "说完马上听懂", "waveform", .voiceLTR, .ltrActionGreen),
        ("对话翻译", "面对面轻松交流", "person.2.wave.2.fill", .conversationLTR, .ltrActionPurple),
        ("实时翻译", "镜头里的文字", "viewfinder.circle.fill", .arLTR, .ltrActionOrange)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                headerLTR
                heroLTR
                quickActionsLTRView
                aiCardsLTR
                recentLTR
                if !membershipLTR.isProLTR {
                    membershipBannerLTR
                }
                footerLTR
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            Task { await appLTR.reloadRecentLTR() }
        }
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            Button {
                navigationLTR.openSidebarLTR()
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("打开菜单")

            VStack(alignment: .leading, spacing: 2) {
                Text("实时翻译")
                    .font(.system(size: 24, weight: .bold))
                Text("看懂世界，从一句话开始")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                navigationLTR.navigateLTR(.membershipLTR)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: membershipLTR.isProLTR ? "crown.fill" : "crown")
                    Text(membershipLTR.isProLTR ? "会员" : "升级")
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(membershipLTR.isProLTR ? .white : themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(membershipLTR.isProLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR))
                )
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var heroLTR: some View {
        Button {
            navigationLTR.navigateLTR(.translateLTR)
        } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                                themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Circle().fill(.white.opacity(0.12)).frame(width: 190, height: 190).offset(x: 180, y: -70)
                Circle().fill(.white.opacity(0.08)).frame(width: 100, height: 100).offset(x: 240, y: 80)
                HStack(alignment: .bottom, spacing: 8) {
                    VStack(alignment: .leading, spacing: 9) {
                        Text("文本翻译")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.82))
                        Text("输入一句话\n马上看懂世界")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(.white)
                            .lineSpacing(2)
                        HStack(spacing: 6) {
                            Text("开始翻译")
                                .font(.system(size: 14, weight: .semibold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.white, in: Capsule())
                    }
                    Spacer()
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Text("你好")
                                .font(.system(size: 13, weight: .semibold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .bold))
                            Text("Hello")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.18), in: Capsule())
                        HStack(spacing: 6) {
                            Text("谢谢")
                                .font(.system(size: 12, weight: .semibold))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 9, weight: .bold))
                            Text("Gracias")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundStyle(.white.opacity(0.94))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(.white.opacity(0.14), in: Capsule())
                    }
                    .offset(y: -18)
                }
                .padding(22)
            }
            .frame(height: 214)
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.25), radius: 24, y: 14)
        }
        .buttonStyle(.plain)
    }

    private var quickActionsLTRView: some View {
        VStack(alignment: .leading, spacing: 12) {
            LTRSectionHeader(titleLTR: "快速开始", subtitleLTR: "选择一种翻译方式")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(quickActionsLTR, id: \.title) { actionLTR in
                    Button {
                        navigationLTR.navigateLTR(actionLTR.route)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: actionLTR.symbol)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(themeLTR.colorLTR(actionLTR.tint, schemeLTRValue: colorSchemeLTR))
                                .frame(width: 40, height: 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        .fill(themeLTR.colorLTR(actionLTR.tint, schemeLTRValue: colorSchemeLTR).opacity(0.12))
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(actionLTR.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.primary)
                                Text(actionLTR.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .ltrGlassCard(cornerLTR: 18)
                        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var aiCardsLTR: some View {
        VStack(alignment: .leading, spacing: 12) {
            LTRSectionHeader(titleLTR: "智能能力", subtitleLTR: "AI 帮你理解与表达")
            Button {
                navigationLTR.navigateLTR(.chatLTR)
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.14))
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
                    }
                    .frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("AI 对话")
                            .font(.system(size: 16, weight: .semibold))
                        Text("用自然语言提问，获得流式回答")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(membershipLTR.remainingLTR(.chatLTR) == Int.max ? "无限" : "\(membershipLTR.remainingLTR(.chatLTR)) 次")")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                }
                .padding(15)
                .ltrGlassCard(cornerLTR: 20)
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                navigationLTR.navigateLTR(.translateLTR)
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR))
                        .frame(width: 48, height: 48)
                        .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR).opacity(0.12), in: Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text("AI 写作工具")
                            .font(.system(size: 16, weight: .semibold))
                        Text("润色、纠错、调整语气与长度")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(15)
                .ltrGlassCard(cornerLTR: 20)
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var recentLTR: some View {
        VStack(alignment: .leading, spacing: 12) {
            LTRSectionHeader(
                titleLTR: "最近翻译",
                subtitleLTR: "继续查看刚才的内容",
                trailingLTR: appLTR.recentRecordsLTR.isEmpty ? nil : "全部",
                trailingActionLTR: appLTR.recentRecordsLTR.isEmpty ? nil : { navigationLTR.navigateLTR(.historyLTR) }
            )
            if appLTR.recentRecordsLTR.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "text.book.closed")
                        .font(.system(size: 20))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    Text("完成第一次翻译后，记录会出现在这里")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
                .padding(16)
                .ltrGlassCard(cornerLTR: 18)
            } else {
                VStack(spacing: 10) {
                    ForEach(appLTR.recentRecordsLTR) { recordLTRValue in
                        Button {
                            navigationLTR.pushLTR(.readingLTR(recordLTRValue.id))
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("\(recordLTRValue.recordLTRSourceName) → \(recordLTRValue.recordLTRTargetName)")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    Text(recordLTRValue.recordLTRSourceText)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Text(recordLTRValue.recordLTRTargetText)
                                        .font(.system(size: 13))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(14)
                            .ltrGlassCard(cornerLTR: 16)
                            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var membershipBannerLTR: some View {
        Button {
            membershipLTR.presentPaywallLTR(sourceLTRValue: "home")
        } label: {
            HStack(spacing: 13) {
                Image(systemName: "sparkles")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.2), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text("解锁无限 AI 能力")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                    Text("无限对话、语境信息与实时画面翻译")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [
                        themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR),
                        themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var footerLTR: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.shield")
            Text("本地优先 · 隐私保护 · 开箱即用")
        }
        .font(.system(size: 11))
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}
