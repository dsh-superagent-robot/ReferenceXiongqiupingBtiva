import SwiftUI

struct SideMenuView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var subs = SubscriptionManager.shared
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Color.black.opacity(0.32)
                    .ignoresSafeArea()
                    .onTapGesture { close() }

                VStack(alignment: .leading, spacing: 0) {
                    header
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 12) {
                            membershipButton
                                .padding(.horizontal, 10)
                                .padding(.bottom, 2)
                            ForEach(Array(AppFeature.sections.enumerated()), id: \.offset) { _, section in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(section.title)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(theme.textTertiary)
                                        .textCase(.uppercase)
                                        .padding(.horizontal, 18)
                                    ForEach(section.items) { item in
                                        menuRow(item)
                                    }
                                }
                            }
                        }
                        .padding(.top, 4)
                        .padding(.bottom, 10)
                    }
                    footer
                }
                .frame(width: min(geo.size.width * 0.84, 340))
                .background(
                    theme.cardBackground
                        .ignoresSafeArea()
                        .shadow(color: .black.opacity(0.25), radius: 28, x: 12, y: 0)
                )
                .transition(.move(edge: .leading))
            }
        }
        .zIndex(40)
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(theme.brandGradient)
                    .frame(width: 44, height: 44)
                Image(systemName: "character.bubble.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("实时翻译")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                Text("Live Translation")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
            Button { close() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(theme.textSecondary)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(theme.fieldBackground))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var membershipButton: some View {
        Button {
            close()
            router.presentPaywall(
                source: "sidebar",
                headline: subs.isPremium ? "你的会员权益已生效" : "解锁全部翻译能力",
                message: subs.isPremium ? "感谢支持，享受无限 AI 对话、语境信息与写作工具。" : "无限 AI 对话、语境信息、写作工具与更多高级能力。"
            )
        } label: {
            HStack(spacing: 8) {
                Image(systemName: subs.isPremium ? "crown.fill" : "sparkles")
                    .font(.system(size: 13, weight: .semibold))
                Text(subs.isPremium ? "会员权益已解锁" : "升级会员，解锁全部能力")
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundColor(theme.accent)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(theme.accent.opacity(0.10))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func menuRow(_ item: AppFeature) -> some View {
        let selected = router.feature == item
        return Button {
            router.open(item)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selected ? .white : theme.textSecondary)
                    .frame(width: 26)
                Text(item.menuTitle)
                    .font(.system(size: 16, weight: selected ? .semibold : .medium))
                    .foregroundColor(selected ? .white : theme.textPrimary)
                Spacer()
                if item == .history, !TranslationStore.shared.records.isEmpty {
                    Text("\(TranslationStore.shared.records.count)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(selected ? .white.opacity(0.85) : theme.textSecondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(selected ? Color.white.opacity(0.18) : theme.fieldBackground))
                }
                if item == .settings {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(selected ? .white.opacity(0.75) : theme.textTertiary)
                }
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 42)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? theme.accent : Color.clear)
            )
            .padding(.horizontal, 10)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityIdentifier("sideMenu-\(item.rawValue)")
    }

    private var footer: some View {
        VStack(spacing: 0) {
            DividerLine()
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("实时翻译")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                    Text("版本 1.0.0 · 本地优先")
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                }
                Spacer()
                Button {
                    close()
                    router.open(.settings)
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(theme.fieldBackground))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
        }
        .padding(.bottom, 8)
    }

    private func close() {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            router.isMenuOpen = false
        }
    }
}
