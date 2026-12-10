import SwiftUI
import UIKit
import StoreKit

// MARK: - 翻译语言

struct LanguageSettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(spacing: 0) {
                        languageRow(title: "源语言", language: settings.sourceLanguage) {
                            router.presentLanguagePicker(.source)
                        }
                        DividerLine().padding(.leading, 16)
                        languageRow(title: "目标语言", language: settings.targetLanguage) {
                            router.presentLanguagePicker(.target)
                        }
                        DividerLine().padding(.leading, 16)
                        Button {
                            settings.swapLanguages()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.left.arrow.right")
                                    .foregroundColor(theme.accent)
                                    .frame(width: 24)
                                Text("交换语言")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                                Spacer()
                            }
                            .padding(16)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text("离线词典")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.textTertiary)
                        HStack {
                            Image(systemName: "arrow.down.circle")
                                .foregroundColor(theme.accent)
                            Text("已下载 \(settings.downloadedLanguages.count) 个语言包")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(theme.textPrimary)
                            Spacer()
                            if !settings.downloadedLanguages.isEmpty {
                                Button("全部删除") {
                                    settings.clearDownloadedLanguages()
                                    ToastCenter.shared.show("已删除全部离线词典")
                                }
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(theme.danger)
                            }
                        }
                        Text("在语言选择页点击下载图标即可保存。离线词典覆盖常用旅行与会话表达。")
                            .font(.system(size: 10))
                            .foregroundColor(theme.textSecondary)
                            .lineSpacing(2)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    HStack(spacing: 10) {
                        Image(systemName: "waveform.circle.fill")
                            .foregroundColor(theme.accent)
                        Text("AI 语音")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                        Spacer()
                        Toggle("", isOn: $settings.isAiVoicesEnabled)
                            .labelsHidden()
                            .tint(theme.accent)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("翻译语言")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func languageRow(title: String, language: AppLanguage, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                    .frame(width: 70, alignment: .leading)
                Text(language.flag)
                Text(language.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(theme.textTertiary)
            }
            .padding(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 主题

struct ThemeSettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("外观模式")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.textTertiary)
                        HStack(spacing: 8) {
                            ForEach(AppearanceMode.allCases) { mode in
                                Button {
                                    theme.appearance = mode
                                } label: {
                                    Text(mode.displayName)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(theme.appearance == mode ? .white : theme.textSecondary)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 40)
                                        .background(Capsule().fill(theme.appearance == mode ? theme.accent : theme.fieldBackground))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("主题")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.textTertiary)
                        HStack(spacing: 12) {
                            ForEach(ThemeID.allCases) { item in
                                themeCard(item)
                            }
                        }
                    }

                    Text("主题会立即应用到全部页面。切换会自动保存，下次打开应用时继续生效。")
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                        .lineSpacing(2)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("主题")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func themeCard(_ item: ThemeID) -> some View {
        let selected = theme.themeId == item
        return Button {
            theme.themeId = item
            theme.hasUserChosenTheme = true
            ToastCenter.shared.show("已切换到\(item.displayName)")
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                ZStack {
                    LinearGradient(colors: item.previewColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    HStack(spacing: 6) {
                        Circle().fill(Color.white.opacity(0.9)).frame(width: 24, height: 24)
                        RoundedRectangle(cornerRadius: 5).fill(Color.white.opacity(0.45)).frame(width: 42, height: 8)
                    }
                }
                .frame(height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.displayName)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        Text(item.detail)
                            .font(.system(size: 9))
                            .foregroundColor(theme.textTertiary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(selected ? theme.accent : theme.textTertiary)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? theme.accent : theme.separator.opacity(0.4), lineWidth: selected ? 1.3 : 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - App 图标

struct AppIconSettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @State private var errorMessage: String?

    private var alternateNames: [String] {
        guard let icons = Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any],
              let alternates = icons["CFBundleAlternateIcons"] as? [String: Any] else {
            return []
        }
        return alternates.keys.sorted()
    }

    private var displayNames: [String] {
        if alternateNames.isEmpty {
            return ["琥珀", "珊瑚粉", "青色", "深灰", "祖母绿", "金色"]
        }
        let chineseNames: [String: String] = [
            "Amber": "琥珀", "CoralPink": "珊瑚粉", "Cyan": "青色", "DarkGray": "深灰",
            "Emerald": "祖母绿", "Gold": "金色", "Indigo": "靛蓝", "Lavender": "薰衣草",
            "LightGreen": "浅绿", "Lime": "青柠", "Midnight": "午夜", "Pink": "粉色",
            "Pride": "多彩", "Purple": "紫色", "Ruby": "宝石红", "Sunset": "日落",
            "Tangerine": "蜜橘", "Trans": "幻彩", "Turquoise": "绿松石"
        ]
        return alternateNames.map { name in
            let key = name.replacingOccurrences(of: "LiveTranslation-", with: "")
                .replacingOccurrences(of: "TranslateNow-", with: "")
            return chineseNames[key] ?? "图标"
        }
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("选择你喜欢的应用图标。点击后立即切换，无需重启应用。")
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 14)], spacing: 16) {
                        iconCell(name: nil, title: "默认", index: 0)
                        ForEach(Array(alternateNames.enumerated()), id: \.offset) { index, name in
                            iconCell(name: name, title: displayNames[index], index: index + 1)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("应用图标")
        .navigationBarTitleDisplayMode(.inline)
        .alert("切换失败", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("知道了") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func iconCell(name: String?, title: String, index: Int) -> some View {
        let selected = (settings.selectedAlternateIcon.isEmpty && name == nil) || settings.selectedAlternateIcon == name
        return Button {
            applyIcon(name)
        } label: {
            VStack(spacing: 7) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(iconGradient(index))
                        .frame(width: 84, height: 84)
                    if let image = iconImage(name) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 84, height: 84)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    } else {
                        Image(systemName: "character.bubble.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(.white)
                    }
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                            .shadow(radius: 3)
                            .offset(x: 32, y: 32)
                    }
                }
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(theme.textSecondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func iconGradient(_ index: Int) -> LinearGradient {
        let colors: [[Color]] = [
            [Color(hex: 0x007AFF), Color(hex: 0x5856D6)],
            [Color(hex: 0xFF9500), Color(hex: 0xFFCC00)],
            [Color(hex: 0xFF6B8B), Color(hex: 0xFF9F0A)],
            [Color(hex: 0x00C7BE), Color(hex: 0x0088FF)],
            [Color(hex: 0x636366), Color(hex: 0x1C1C1E)],
            [Color(hex: 0x34C759), Color(hex: 0x00C7BE)],
            [Color(hex: 0xFFD60A), Color(hex: 0xFF9500)],
            [Color(hex: 0x5856D6), Color(hex: 0xAF52DE)],
            [Color(hex: 0xCFA6FF), Color(hex: 0x9B7BFF)],
            [Color(hex: 0x9BE15D), Color(hex: 0x00C9A7)],
            [Color(hex: 0xD4FF3C), Color(hex: 0x76B852)],
            [Color(hex: 0x232526), Color(hex: 0x414345)],
            [Color(hex: 0xFF9A9E), Color(hex: 0xFAD0C4)],
            [Color(hex: 0xFF3CAC), Color(hex: 0x784BA0)],
            [Color(hex: 0x8E2DE2), Color(hex: 0x4A00E0)],
            [Color(hex: 0xFF512F), Color(hex: 0xF09819)],
            [Color(hex: 0xFF8D28), Color(hex: 0xFFCC00)],
            [Color(hex: 0x00B4DB), Color(hex: 0x0083B0)],
            [Color(hex: 0x00F2FE), Color(hex: 0x4FACFE)]
        ]
        return LinearGradient(colors: colors[index % colors.count], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private func iconImage(_ name: String?) -> UIImage? {
        guard let name else { return nil }
        return UIImage(named: name)
    }

    private func applyIcon(_ name: String?) {
        guard UIApplication.shared.supportsAlternateIcons else {
            errorMessage = "当前设备不支持更换应用图标。"
            return
        }
        UIApplication.shared.setAlternateIconName(name) { error in
            DispatchQueue.main.async {
                if let error {
                    errorMessage = "更换图标失败：\(error.localizedDescription)"
                } else {
                    settings.selectedAlternateIcon = name ?? ""
                    ToastCenter.shared.show("应用图标已更新")
                }
            }
        }
    }
}

// MARK: - 隐私设置

struct PrivacySettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @State private var showPrivacy = false

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 0) {
                        privacyToggle(icon: "chart.bar", title: "分享使用分析", detail: "帮助改进翻译体验", isOn: $settings.shareAnalytics)
                        DividerLine().padding(.leading, 16)
                        privacyToggle(icon: "megaphone", title: "个性化广告", detail: "当前版本不投放广告", isOn: $settings.personalizedAds)
                        DividerLine().padding(.leading, 16)
                        privacyToggle(icon: "speedometer", title: "分享性能数据", detail: "发送崩溃与性能信息", isOn: $settings.sharePerformance)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    Text("隐私设置目前保存在本机。接入服务端账号后，可按服务端资料同步。")
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                        .lineSpacing(2)

                    Button {
                        showPrivacy = true
                    } label: {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(theme.accent)
                            Text("查看完整隐私政策")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(theme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(theme.textTertiary)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(theme.cardBackground)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("隐私设置")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPrivacy) {
            LegalTextView(title: "隐私政策", content: PaywallView.privacyText)
        }
    }

    private func privacyToggle(icon: String, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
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
        .padding(16)
    }
}

// MARK: - 条款与隐私

struct TermsPrivacyView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showTerms = false
    @State private var showPrivacy = false

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 12) {
                legalRow(icon: "doc.text", title: "用户协议") { showTerms = true }
                legalRow(icon: "hand.raised", title: "隐私政策") { showPrivacy = true }
                NavigationLink {
                    PrivacySettingsView()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "gearshape.2")
                            .foregroundColor(theme.accent)
                            .frame(width: 24)
                        Text("隐私设置")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(theme.textTertiary)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(theme.cardBackground)
                    )
                }
                .buttonStyle(.plain)
                Text("隐私政策地址：https://fuyixi.com/shishifanyi/privacy.html")
                    .font(.system(size: 9))
                    .foregroundColor(theme.textTertiary)
                Spacer()
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("条款与隐私")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showTerms) {
            LegalTextView(title: "用户协议", content: PaywallView.termsText)
        }
        .sheet(isPresented: $showPrivacy) {
            LegalTextView(title: "隐私政策", content: PaywallView.privacyText)
        }
    }

    private func legalRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(theme.accent)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(theme.textTertiary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.cardBackground)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 设备详情

struct DeviceDetailsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showCopied = false

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private var deviceModel: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machine = withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
        return machine
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(theme.accent.opacity(0.10))
                                .frame(width: 86, height: 86)
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 38, weight: .medium))
                                .foregroundColor(theme.accent)
                        }
                        Text(UIDevice.current.name)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        StatusBadge(text: "当前设备", icon: "checkmark.circle.fill", color: theme.success)
                    }
                    .padding(.vertical, 18)

                    VStack(spacing: 0) {
                        InfoRow(title: "设备型号", value: deviceModel, icon: "iphone")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "系统版本", value: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)", icon: "gearshape")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "应用版本", value: appVersion, icon: "app.badge")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "应用标识", value: "com.translator.camera.clue", icon: "number")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "设备标识", value: String((UIDevice.current.identifierForVendor?.uuidString ?? "未知").prefix(8)) + "…", icon: "lock")
                    }
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    Text("本应用不要求登录任何应用账号。设备标识仅用于本机诊断，不会上传。")
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                        .lineSpacing(2)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("设备详情")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Siri 快捷指令

struct SiriShortcutsView: View {
    @ObservedObject private var theme = ThemeManager.shared

    private let shortcuts: [(title: String, detail: String, icon: String)] = [
        ("文本翻译", "打开文本翻译并输入内容", "text.alignleft"),
        ("拍照翻译", "直接打开相机取景页", "camera.fill"),
        ("对话翻译", "进入双向对话翻译", "bubble.left.and.bubble.right.fill"),
        ("翻译历史", "查看已保存的翻译记录", "clock.arrow.circlepath")
    ]

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("在「快捷指令」App 中搜索实时翻译，即可添加以下动作，或直接对 Siri 说「用实时翻译…」。")
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                        .lineSpacing(3)
                    VStack(spacing: 0) {
                        ForEach(Array(shortcuts.enumerated()), id: \.offset) { index, shortcut in
                            HStack(spacing: 12) {
                                Image(systemName: shortcut.icon)
                                    .foregroundColor(theme.accent)
                                    .frame(width: 26)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(shortcut.title)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(theme.textPrimary)
                                    Text(shortcut.detail)
                                        .font(.system(size: 10))
                                        .foregroundColor(theme.textTertiary)
                                }
                                Spacer()
                            }
                            .padding(14)
                            if index < shortcuts.count - 1 {
                                DividerLine().padding(.leading, 52)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )
                    Button {
                        if let url = URL(string: "shortcuts://") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "square.2.layers.3d")
                            Text("打开快捷指令 App")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Capsule().fill(theme.accent.opacity(0.10)))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Siri 快捷指令")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Apple Watch

struct WatchInfoView: View {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(theme.brandGradient)
                            .frame(height: 170)
                        VStack(spacing: 8) {
                            Image(systemName: "applewatch")
                                .font(.system(size: 48, weight: .medium))
                                .foregroundColor(.white)
                            Text("Apple Watch 翻译")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            Text("抬腕即可进行语音翻译")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.75))
                        }
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        watchFeature(icon: "mic.fill", title: "系统听写", detail: "使用 watchOS 听写输入文字后翻译")
                        watchFeature(icon: "globe", title: "语言选择", detail: "在 Watch 上选择目标语言，与 iPhone 同源")
                        watchFeature(icon: "speaker.wave.2.fill", title: "译文朗读", detail: "翻译完成后自动朗读译文")
                        watchFeature(icon: "arrow.triangle.2.circlepath", title: "本地词典", detail: "常用表达无需网络也能翻译")
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )
                    Text("请确保 Apple Watch 已与 iPhone 配对，并在 Watch App 中安装实时翻译。表盘小组件需要额外的扩展目标，当前构建未包含。")
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                        .lineSpacing(2)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Apple Watch")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func watchFeature(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(theme.accent)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
            }
            Spacer()
        }
    }
}

// MARK: - 键盘引导

struct KeyboardGuideView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    private let steps: [(title: String, detail: String, icon: String)] = [
        ("添加键盘", "打开系统设置 → 通用 → 键盘 → 键盘 → 添加新键盘，选择「实时翻译」。", "keyboard"),
        ("允许完全访问", "在键盘列表中点击「实时翻译」，打开「允许完全访问」，以启用离线翻译与剪贴板能力。", "lock.open"),
        ("选择键盘", "在任意输入框中长按地球图标，选择「实时翻译」键盘。", "globe"),
        ("开始使用", "在键盘输入框中输入文字，点击翻译键即可获得译文。", "checkmark.seal")
    ]

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("键盘引导")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        Text("4 步启用实时翻译键盘")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(theme.textSecondary)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(theme.fieldBackground))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { index, item in
                            stepCard(index: index, item: item)
                        }
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("前往系统设置")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Capsule().fill(theme.accent))
                        }
                        .buttonStyle(PressableButtonStyle())
                        Text("键盘扩展需要单独安装并授权。当前版本的键盘引导页与设置入口可用。")
                            .font(.system(size: 9))
                            .foregroundColor(theme.textTertiary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle("键盘引导")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stepCard(index: Int, item: (title: String, detail: String, icon: String)) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(index == 0 ? theme.accent : theme.accent.opacity(0.12))
                    .frame(width: 38, height: 38)
                if index == 0 {
                    Image(systemName: item.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                } else {
                    Text("\(index + 1)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(theme.accent)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text(item.detail)
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
                    .lineSpacing(3)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(theme.separator.opacity(0.35), lineWidth: 0.7)
        )
    }
}

// MARK: - FaceTime 通话翻译

struct FaceTimeTranslationView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showInfo = false

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(theme.brandGradient)
                            .frame(height: 170)
                        VStack(spacing: 8) {
                            Image(systemName: "video.badge.waveform")
                                .font(.system(size: 44, weight: .medium))
                                .foregroundColor(.white)
                            Text("FaceTime 通话翻译")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            Text("通过 SharePlay 与通话中的朋友实时互译")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.75))
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("使用方式")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        instructionRow("1", "在 FaceTime 通话中打开 SharePlay")
                        instructionRow("2", "选择「实时翻译 · 通话翻译」")
                        instructionRow("3", "双方加入后，选择语言并开始说话")
                        instructionRow("4", "翻译会以字幕形式显示在通话中")
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("可用性")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        Text("通话翻译需要在支持 SharePlay 的设备与系统版本上使用，并需要在 Xcode 工程中配置 Group Activities 权限。当前构建未启用该权限，入口与降级提示可用。")
                            .font(.system(size: 11))
                            .foregroundColor(theme.textSecondary)
                            .lineSpacing(3)
                        Text("SharePlay 不可用时的提示：SharePlay 当前不可用 / 无法激活 SharePlay / 离开会丢失当前会话。")
                            .font(.system(size: 10))
                            .foregroundColor(theme.textTertiary)
                            .lineSpacing(2)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    PrimaryActionButton(title: "发起通话翻译", icon: "person.badge.plus") {
                        showInfo = true
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("FaceTime 通话翻译")
        .navigationBarTitleDisplayMode(.inline)
        .alert("SharePlay 暂不可用", isPresented: $showInfo) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("请在 FaceTime 通话中通过 SharePlay 发起，或联系开发者启用 Group Activities 权限。")
        }
    }

    private func instructionRow(_ index: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Text(index)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(theme.accent)
                .frame(width: 20, height: 20)
                .background(Circle().fill(theme.accent.opacity(0.10)))
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(2)
            Spacer()
        }
    }
}

// MARK: - 关于

struct AboutView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var showTerms = false
    @State private var showPrivacy = false

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(theme.brandGradient)
                                .frame(width: 96, height: 96)
                            Image(systemName: "character.bubble.fill")
                                .font(.system(size: 42, weight: .medium))
                                .foregroundColor(.white)
                        }
                        Text("实时翻译")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        Text("Live Translation · 版本 1.0.0")
                            .font(.system(size: 11))
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.top, 12)

                    VStack(spacing: 0) {
                        InfoRow(title: "应用名称", value: "实时翻译", icon: "app")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "英文名称", value: "Live Translation", icon: "globe")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "开发者", value: "xiongqiuping", icon: "hammer")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "客服邮箱", value: "xiongqiuping_dev@163.com", icon: "envelope")
                        DividerLine().padding(.leading, 32)
                        InfoRow(title: "应用标识", value: "com.translator.camera.clue", icon: "number")
                    }
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        Text("关于翻译能力")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        Text("当前版本使用设备端文字识别、语音识别与内置词典完成翻译；云端翻译、AI 与新闻服务需要配置自有的服务凭据后才能启用。未配置时会使用本地能力并明确标注。")
                            .font(.system(size: 11))
                            .foregroundColor(theme.textSecondary)
                            .lineSpacing(3)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(theme.cardBackground)
                    )

                    HStack(spacing: 10) {
                        Button("用户协议") { showTerms = true }
                        Button("隐私政策") { showPrivacy = true }
                        Button("客服邮箱") {
                            if let url = URL(string: "mailto:xiongqiuping_dev@163.com") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.accent)
                    .buttonStyle(.plain)

                    Text("© 2026 实时翻译。保留所有权利。")
                        .font(.system(size: 9))
                        .foregroundColor(theme.textTertiary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("更多")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showTerms) {
            LegalTextView(title: "用户协议", content: PaywallView.termsText)
        }
        .sheet(isPresented: $showPrivacy) {
            LegalTextView(title: "隐私政策", content: PaywallView.privacyText)
        }
    }
}
