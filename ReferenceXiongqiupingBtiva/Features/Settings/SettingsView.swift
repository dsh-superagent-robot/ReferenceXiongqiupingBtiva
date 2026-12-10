import SwiftUI
import UIKit
import StoreKit

enum SettingsRoute: Hashable {
    case languageSettings
    case theme
    case appIcon
    case privacySettings
    case termsPrivacy
    case deviceDetails
    case siriShortcuts
    case watch
    case keyboardGuide
    case faceTime
    case about
}

struct SettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var subscriptions = SubscriptionManager.shared
    @ObservedObject private var store = TranslationStore.shared
    @EnvironmentObject private var router: AppRouter

    @State private var path: [SettingsRoute] = []
    @State private var showModelSelector = false
    @State private var showClearConfirm = false
    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var showIsolationAlert = false

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        PageHeader(
                            title: "设置",
                            subtitle: "翻译、外观与隐私",
                            trailing: AnyView(
                                Button {
                                    router.presentPaywall(
                                        source: "settings",
                                        headline: subscriptions.isPremium ? "会员权益已生效" : "升级会员",
                                        message: "解锁无限 AI 对话、语境信息与写作工具。"
                                    )
                                } label: {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(theme.accent)
                                        .frame(width: 40, height: 40)
                                        .background(Circle().fill(theme.accent.opacity(0.10)))
                                }
                                .buttonStyle(.plain)
                            )
                        )

                        memberCard
                        translationGroup
                        aiGroup
                        appearanceGroup
                        systemGroup
                        dataGroup
                        aboutGroup
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                    .frame(maxWidth: 780)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: SettingsRoute.self) { route in
                destination(for: route)
            }
        }
        .sheet(isPresented: $showModelSelector) {
            ModelSelectorView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
        .alert("清除全部历史？", isPresented: $showClearConfirm) {
            Button("清除", role: .destructive) {
                store.clearAll()
                ToastCenter.shared.show("历史记录已清除")
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("翻译历史与收藏都会被删除，且无法恢复。")
        }
    }

    @ViewBuilder
    private func destination(for route: SettingsRoute) -> some View {
        switch route {
        case .languageSettings:
            LanguageSettingsView()
        case .theme:
            ThemeSettingsView()
        case .appIcon:
            AppIconSettingsView()
        case .privacySettings:
            PrivacySettingsView()
        case .termsPrivacy:
            TermsPrivacyView()
        case .deviceDetails:
            DeviceDetailsView()
        case .siriShortcuts:
            SiriShortcutsView()
        case .watch:
            WatchInfoView()
        case .keyboardGuide:
            KeyboardGuideView()
        case .faceTime:
            FaceTimeTranslationView()
        case .about:
            AboutView()
        }
    }

    // MARK: - 会员卡

    private var memberCard: some View {
        Button {
            router.presentPaywall(
                source: "settings_member",
                headline: subscriptions.isPremium ? "会员权益已生效" : "升级会员，解锁全部能力",
                message: subscriptions.isPremium ? "感谢支持，全部高级能力已解锁。" : "无限 AI 对话、语境信息、写作工具与高级模型。"
            )
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(theme.brandGradient)
                        .frame(width: 54, height: 54)
                    Image(systemName: subscriptions.isPremium ? "crown.fill" : "crown")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(subscriptions.isPremium ? "会员权益已生效" : "实时翻译会员")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    Text(subscriptions.isPremium ? "全部高级能力已解锁" : "3 天免费试用，随时取消")
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(theme.textTertiary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(theme.accent.opacity(0.18), lineWidth: 0.8)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityIdentifier("settingsMembership")
    }

    // MARK: - 分组

    private var translationGroup: some View {
        settingsGroup(title: "翻译") {
            settingsRow(icon: "character.book.closed", title: "翻译语言", value: "\(settings.sourceLanguage.name) → \(settings.targetLanguage.name)") {
                path.append(.languageSettings)
            }
            divider
            settingsRow(icon: "cpu", title: "翻译模型", value: TranslationModels.model(id: settings.translationModel).title) {
                showModelSelector = true
            }
            divider
            settingsRow(icon: "arrow.down.circle", title: "离线词典", value: "已下载 \(settings.downloadedLanguages.count) 个") {
                path.append(.languageSettings)
            }
        }
    }

    private var aiGroup: some View {
        settingsGroup(title: "AI 能力") {
            toggleRow(icon: "text.magnifyingglass", title: "AI 语境化", detail: "词典、同义词、例句", isOn: $settings.isAiContextualizationEnabled)
            divider
            toggleRow(icon: "textformat.abc", title: "AI 音译", detail: "在译文下显示发音", isOn: Binding(
                get: { settings.isAiTransliterationEnabled },
                set: { settings.setAiTransliteration($0) }
            ))
            divider
            toggleRow(icon: "waveform", title: "AI 语音", detail: "更自然的译文朗读", isOn: $settings.isAiVoicesEnabled)
            divider
            toggleRow(icon: "character.phonetic", title: "普通音译", detail: "关闭时同时关闭 AI 音译", isOn: Binding(
                get: { settings.transliteration },
                set: { settings.setTransliteration($0) }
            ))
        }
    }

    private var appearanceGroup: some View {
        settingsGroup(title: "外观") {
            settingsRow(icon: "paintpalette", title: "主题", value: theme.themeId.displayName) {
                path.append(.theme)
            }
            divider
            settingsRow(icon: "app.dashed", title: "应用图标", value: settings.selectedAlternateIcon.isEmpty ? "默认" : "已自定义") {
                path.append(.appIcon)
            }
            divider
            settingsRow(icon: "circle.lefthalf.filled", title: "外观模式", value: theme.appearance.displayName) {
                path.append(.theme)
            }
        }
    }

    private var systemGroup: some View {
        settingsGroup(title: "系统与扩展") {
            settingsRow(icon: "square.2.layers.3d", title: "Siri 快捷指令", value: "4 个") {
                path.append(.siriShortcuts)
            }
            divider
            settingsRow(icon: "keyboard", title: "键盘引导", value: "4 步") {
                path.append(.keyboardGuide)
            }
            divider
            settingsRow(icon: "applewatch", title: "Apple Watch", value: "语音翻译") {
                path.append(.watch)
            }
            divider
            settingsRow(icon: "person.badge.plus", title: "FaceTime 通话翻译", value: "SharePlay") {
                path.append(.faceTime)
            }
            divider
            toggleRow(icon: "bell", title: "通知", detail: "课程与订阅提醒", isOn: $settings.notificationsEnabled)
            divider
            toggleRow(icon: "speaker.wave.2", title: "音效", detail: "操作时播放轻提示音", isOn: $settings.soundEffects)
        }
    }

    private var dataGroup: some View {
        settingsGroup(title: "数据") {
            settingsRow(icon: "trash", title: "清除历史", value: "\(store.records.count) 条", tint: theme.danger) {
                showClearConfirm = true
            }
            divider
            settingsRow(icon: "doc.richtext", title: "导出全部 PDF", value: nil) {
                exportAll()
            }
            divider
            settingsRow(icon: "arrow.counterclockwise", title: "恢复购买", value: nil) {
                restorePurchases()
            }
            divider
            settingsRow(icon: "hand.raised", title: "隐私设置", value: nil) {
                path.append(.privacySettings)
            }
        }
    }

    private var aboutGroup: some View {
        settingsGroup(title: "关于") {
            settingsRow(icon: "info.circle", title: "更多", value: "版本 1.0.0") {
                path.append(.about)
            }
            divider
            settingsRow(icon: "iphone", title: "设备详情", value: nil) {
                path.append(.deviceDetails)
            }
            divider
            settingsRow(icon: "doc.text", title: "条款与隐私", value: nil) {
                path.append(.termsPrivacy)
            }
            divider
            settingsRow(icon: "square.and.arrow.up", title: "分享 App", value: nil) {
                shareApp()
            }
            divider
            settingsRow(icon: "star", title: "评分", value: nil) {
                RateAppHelper.requestReview()
            }
            divider
            HStack {
                Image(systemName: "envelope")
                    .foregroundColor(theme.textSecondary)
                    .frame(width: 24)
                Text("联系客服")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Text("xiongqiuping_dev@163.com")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
            }
            .padding(.vertical, 12)
        }
    }

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.textTertiary)
                .textCase(.uppercase)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(theme.separator.opacity(0.35), lineWidth: 0.7)
            )
        }
    }

    private var divider: some View {
        DividerLine().padding(.leading, 34)
    }

    private func settingsRow(icon: String, title: String, value: String?, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(tint ?? theme.accent)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(tint ?? theme.textPrimary)
                Spacer()
                if let value {
                    Text(value)
                        .font(.system(size: 11))
                        .foregroundColor(theme.textTertiary)
                        .lineLimit(1)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(theme.textTertiary)
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("settingsRow-\(title)")
    }

    private func toggleRow(icon: String, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(theme.accent)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                Text(detail)
                    .font(.system(size: 9))
                    .foregroundColor(theme.textTertiary)
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(theme.accent)
                .scaleEffect(0.9)
        }
        .padding(.vertical, 9)
    }

    private func exportAll() {
        guard !store.records.isEmpty else {
            ToastCenter.shared.show("暂无翻译记录可导出", icon: "doc", color: .orange)
            return
        }
        do {
            let url = try PDFExporter.export(records: store.sortedRecords, title: "我的翻译")
            shareItems = [url]
            showShare = true
        } catch {
            ToastCenter.shared.show(error.localizedDescription, icon: "exclamationmark.circle", color: .orange)
        }
    }

    private func restorePurchases() {
        Task {
            await subscriptions.restorePurchases()
            if subscriptions.isPremium {
                ToastCenter.shared.show("已恢复会员权益")
            }
        }
    }

    private func shareApp() {
        shareItems = ["实时翻译 · Live Translation", "https://apps.apple.com/app/id6844418490"]
        showShare = true
    }
}
