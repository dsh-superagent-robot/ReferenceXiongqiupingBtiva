import SwiftUI
import UIKit

// MARK: - 语义色（37 槽位）

enum SemanticColor: Int, CaseIterable {
    case airAction = 0
    case airActionBlue
    case airActionGreen
    case airActionIndigo
    case airActionOrange
    case airActionPurple
    case airActionRed
    case airLabelDisabled
    case airLabelSecondary
    case airBackground
    case airBackgroundQuaternary
    case airBackgroundSecondary
    case airBackgroundTertiary
    case airBgStop1
    case airBgStop2
    case airPrimaryFill
    case airQuaternaryFill
    case airSecondaryFill
    case airSegmentedSelection
    case airTertiaryFill
    case airForegroundLabel
    case airLabel
    case airLabelQuaternary
    case airLabelTertiary
    case airOverlay
    case airSeparator
    case airSeparatorNonOpaque
    case airStatusError
    case airStatusInfo
    case airStatusSuccess
    case airStatusWarning
    case airContextMenuBackground
    case airAccentBrand
    case airActionBlue20
    case airBackgroundPure
    case airBackgroundSheet
    case airSelectedTabLabel
}

enum ThemeID: String, CaseIterable, Identifiable {
    case standard = "default"
    case tangerine = "tangerine"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .standard: return "经典蓝"
        case .tangerine: return "蜜橘橙"
        }
    }

    var detail: String {
        switch self {
        case .standard: return "清爽、专注，适合日常翻译"
        case .tangerine: return "温暖、醒目，阅读时更有活力"
        }
    }

    var previewColors: [Color] {
        switch self {
        case .standard:
            return [Color(hex: 0x007AFF), Color(hex: 0x5AC8FA), Color(hex: 0xF2F2F7)]
        case .tangerine:
            return [Color(hex: 0xFF8D28), Color(hex: 0xFFCC00), Color(hex: 0xFAF0E8)]
        }
    }
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - ThemeManager

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    static let isNewOS: Bool = {
        ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26
    }()

    @Published var themeId: ThemeID {
        didSet { UserDefaults.standard.set(themeId.rawValue, forKey: Keys.themeId) }
    }

    @Published var appearance: AppearanceMode {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    /// 由「更换主题」页写入，用于展示用户是否主动选择过主题
    var hasUserChosenTheme: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.hasChosenTheme) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.hasChosenTheme) }
    }

    private enum Keys {
        static let themeId = "appThemeId"
        static let appearance = "appAppearance"
        static let hasChosenTheme = "hasUserChosenTheme"
    }

    private init() {
        let rawTheme = UserDefaults.standard.string(forKey: Keys.themeId) ?? ThemeID.standard.rawValue
        themeId = ThemeID(rawValue: rawTheme) ?? .standard
        let rawAppearance = UserDefaults.standard.string(forKey: Keys.appearance) ?? AppearanceMode.system.rawValue
        appearance = AppearanceMode(rawValue: rawAppearance) ?? .system
    }

    var forcedColorScheme: ColorScheme? { appearance.colorScheme }

    func color(_ slot: SemanticColor) -> Color {
        Color(uiColor: uiColor(slot))
    }

    func uiColor(_ slot: SemanticColor) -> UIColor {
        UIColor { [themeId] traits in
            Self.paletteColor(theme: themeId, slot: slot, scheme: traits.userInterfaceStyle)
        }
    }

    // MARK: 语义色取值

    static func paletteColor(theme: ThemeID, slot: SemanticColor, scheme: UIUserInterfaceStyle) -> UIColor {
        let dark = scheme == .dark
        let newOS = isNewOS

        // 品牌色只影响 7 个槽位：先取默认值，再按主题覆盖。
        if theme == .tangerine {
            switch slot {
            case .airAction, .airLabelDisabled, .airAccentBrand, .airSelectedTabLabel:
                return dark ? UIColor(hex: 0xFF9230) : UIColor(hex: 0xFF8D28)
            case .airBgStop1:
                return dark ? UIColor(hex: 0x341F0D) : UIColor(hex: 0xFAF0E8)
            case .airBgStop2:
                return dark ? UIColor(hex: 0x120802) : UIColor(hex: 0xFAF7F5)
            default:
                break
            }
        }

        switch slot {
        case .airAction, .airActionBlue, .airAccentBrand:
            if newOS { return dark ? UIColor(hex: 0x0A84FF) : UIColor(hex: 0x007AFF) }
            return dark ? UIColor(hex: 0x0091FF) : UIColor(hex: 0x0088FF)
        case .airActionGreen:
            return dark ? UIColor(hex: 0x30D158) : UIColor(hex: 0x34C759)
        case .airActionIndigo:
            return dark ? UIColor(hex: 0x6B5DFF) : UIColor(hex: 0x6155F5)
        case .airActionOrange:
            if newOS { return dark ? UIColor(hex: 0xFF9F0A) : UIColor(hex: 0xFF9500) }
            return dark ? UIColor(hex: 0xFF9230) : UIColor(hex: 0xFF8D28)
        case .airActionPurple:
            if newOS { return dark ? UIColor(hex: 0xBF5AF2) : UIColor(hex: 0xAF52DE) }
            return dark ? UIColor(hex: 0xDB34F2) : UIColor(hex: 0xCB30E0)
        case .airActionRed:
            if newOS { return dark ? UIColor(hex: 0xFF453A) : UIColor(hex: 0xFF3B30) }
            return dark ? UIColor(hex: 0xFF4245) : UIColor(hex: 0xFF383C)
        case .airLabelDisabled:
            if newOS { return dark ? UIColor(hex: 0x0A84FF) : UIColor(hex: 0x007AFF) }
            return dark ? UIColor(hex: 0x0091FF) : UIColor(hex: 0x0088FF)
        case .airLabelSecondary:
            return dark ? UIColor(hex: 0xEBEBF5, alpha: 0.06) : UIColor(hex: 0x3C3C43, alpha: 0.18)
        case .airBackground:
            if dark {
                if newOS { return UIColor(hex: 0x0A84FF) }
                return UIColor(hex: 0x0091FF)
            }
            return UIColor(hex: 0xF2F2F7)
        case .airBackgroundQuaternary:
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.18) : UIColor(hex: 0xFFFFFF)
        case .airBackgroundSecondary:
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.08) : UIColor(hex: 0xFFFFFF)
        case .airBackgroundTertiary:
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.12) : UIColor(hex: 0xF2F2F7)
        case .airBgStop1:
            return dark ? UIColor(hex: 0x0D2034) : UIColor(hex: 0xFBFAFA)
        case .airBgStop2:
            return dark ? UIColor(hex: 0x0D2034) : UIColor(hex: 0xEFEFEF)
        case .airPrimaryFill:
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.28) : UIColor(hex: 0x787878)
        case .airQuaternaryFill:
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.06) : UIColor(hex: 0x787878, alpha: 0.08)
        case .airSecondaryFill:
            if newOS { return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.06) : UIColor(hex: 0x787880, alpha: 0.08) }
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.06) : UIColor(hex: 0x787878, alpha: 0.16)
        case .airSegmentedSelection:
            return dark ? UIColor(hex: 0x6C6C71) : UIColor(hex: 0xE5E5EA)
        case .airTertiaryFill:
            if newOS { return dark ? UIColor(hex: 0xFFFFFF) : UIColor(hex: 0x787880, alpha: 0.12) }
            return dark ? UIColor(hex: 0xFFFFFF) : UIColor(hex: 0x767680, alpha: 0.12)
        case .airForegroundLabel, .airLabel:
            return UIColor(hex: 0xFFFFFF)
        case .airLabelQuaternary, .airLabelTertiary:
            return dark ? UIColor(hex: 0xEBEBF5, alpha: 0.06) : UIColor(hex: 0x3C3C43, alpha: 0.18)
        case .airOverlay:
            if newOS {
                return dark ? UIColor(hex: 0xEBEBF5, alpha: 0.06) : UIColor(hex: 0xFFFFFF, alpha: 0.18)
            }
            return dark ? UIColor(hex: 0x121212, alpha: 0.56) : UIColor(hex: 0x29293A, alpha: 0.23)
        case .airSeparator:
            if newOS { return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.06) : UIColor(hex: 0xC6C6C8) }
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.56) : UIColor(hex: 0xC6C6C8)
        case .airSeparatorNonOpaque:
            if newOS { return dark ? UIColor(hex: 0x545456, alpha: 0.06) : UIColor(hex: 0x545456, alpha: 0.3) }
            return dark ? UIColor(hex: 0xFFFFFF, alpha: 0.17) : UIColor(hex: 0xFFFFFF)
        case .airStatusError:
            if newOS { return dark ? UIColor(hex: 0xFF453A) : UIColor(hex: 0xFF3B30) }
            return dark ? UIColor(hex: 0xFF4245) : UIColor(hex: 0xFF383C)
        case .airStatusInfo:
            if newOS { return dark ? UIColor(hex: 0x0A84FF) : UIColor(hex: 0x007AFF) }
            return dark ? UIColor(hex: 0x0091FF) : UIColor(hex: 0x0088FF)
        case .airStatusSuccess:
            return dark ? UIColor(hex: 0x30D158) : UIColor(hex: 0x34C759)
        case .airStatusWarning:
            if newOS { return dark ? UIColor(hex: 0xFFD60A) : UIColor(hex: 0xFFCC00) }
            return dark ? UIColor(hex: 0xFFD600) : UIColor(hex: 0xFFCC00)
        case .airContextMenuBackground:
            return newOS ? UIColor(hex: 0x505050, alpha: 0.9) : UIColor(hex: 0xF3F3F3, alpha: 0.9)
        case .airActionBlue20:
            if newOS { return dark ? UIColor(hex: 0x0A84FF, alpha: 0.2) : UIColor(hex: 0x007AFF, alpha: 0.2) }
            return dark ? UIColor(hex: 0x0091FF, alpha: 0.2) : UIColor(hex: 0x0088FF, alpha: 0.2)
        case .airBackgroundPure:
            return dark ? UIColor(hex: 0x1C1C1E) : UIColor(hex: 0xFFFFFF)
        case .airBackgroundSheet:
            return dark ? UIColor(hex: 0x1C1C1E) : UIColor(hex: 0xF2F2F7)
        case .airSelectedTabLabel:
            if newOS { return dark ? UIColor(hex: 0xFFFFFF) : UIColor(hex: 0x0088FF) }
            return UIColor(hex: 0x0088FF)
        }
    }
}

// MARK: - 语义角色（组件取值）

extension ThemeManager {
    var accent: Color { color(.airAction) }

    var textPrimary: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: 0xF2F2F7) : UIColor(hex: 0x2B2B33)
        })
    }

    var textSecondary: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: 0xEBEBF5, alpha: 0.62)
                : UIColor(hex: 0x3C3C43, alpha: 0.6)
        })
    }

    var textTertiary: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: 0xEBEBF5, alpha: 0.38)
                : UIColor(hex: 0x3C3C43, alpha: 0.36)
        })
    }

    var cardBackground: Color {
        Color(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark { return UIColor(hex: 0x161C25) }
            return UIColor(hex: 0xFFFFFF)
        })
    }

    var elevatedBackground: Color {
        Color(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark { return UIColor(hex: 0x1E2631) }
            return UIColor(hex: 0xFBFAFC)
        })
    }

    var fieldBackground: Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: 0xFFFFFF, alpha: 0.07)
                : UIColor(hex: 0x787880, alpha: 0.08)
        })
    }

    var separator: Color { color(.airSeparator) }

    var danger: Color { color(.airStatusError) }
    var success: Color { color(.airStatusSuccess) }
    var warning: Color { color(.airStatusWarning) }
    var info: Color { color(.airStatusInfo) }

    var backgroundGradient: LinearGradient {
        let colors: [Color]
        if themeId == .tangerine {
            colors = [color(.airBgStop1), color(.airBgStop2)]
        } else {
            colors = [color(.airBgStop1), color(.airBgStop2)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var brandGradient: LinearGradient {
        LinearGradient(
            colors: [color(.airAction), color(.airActionIndigo)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var isDark: Bool {
        switch appearance {
        case .dark: return true
        case .light: return false
        case .system: return UITraitCollection.current.userInterfaceStyle == .dark
        }
    }
}

// MARK: - 十六进制颜色

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
