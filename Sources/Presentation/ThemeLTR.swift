// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

enum LTRThemeID: String, CaseIterable, Identifiable, Sendable {
    case defaultLTR
    case tangerineLTR

    var id: String { rawValue }

    var themeLTRTitle: String {
        switch self {
        case .defaultLTR: return "默认蓝"
        case .tangerineLTR: return "暖橙"
        }
    }

    var themeLTRSubtitle: String {
        switch self {
        case .defaultLTR: return "清爽、专注的蓝色品牌"
        case .tangerineLTR: return "温暖、有活力的橙色品牌"
        }
    }
}

enum LTRAppearanceMode: String, CaseIterable, Identifiable, Sendable {
    case systemLTR
    case lightLTR
    case darkLTR

    var id: String { rawValue }

    var appearanceLTRTitle: String {
        switch self {
        case .systemLTR: return "跟随系统"
        case .lightLTR: return "浅色"
        case .darkLTR: return "深色"
        }
    }
}

enum LTRSemanticColor: String, CaseIterable, Sendable {
    case ltrAction
    case ltrActionBlue
    case ltrActionGreen
    case ltrActionIndigo
    case ltrActionOrange
    case ltrActionPurple
    case ltrActionRed
    case ltrLabelDisabled
    case ltrLabelSecondary
    case ltrBackground
    case ltrBackgroundQuaternary
    case ltrBackgroundSecondary
    case ltrBackgroundTertiary
    case ltrBgStop1
    case ltrBgStop2
    case ltrPrimaryFill
    case ltrQuaternaryFill
    case ltrSecondaryFill
    case ltrSegmentedSelection
    case ltrTertiaryFill
    case ltrForegroundLabel
    case ltrLabel
    case ltrLabelQuaternary
    case ltrLabelTertiary
    case ltrOverlay
    case ltrSeparator
    case ltrSeparatorNonOpaque
    case ltrStatusError
    case ltrStatusInfo
    case ltrStatusSuccess
    case ltrStatusWarning
    case ltrContextMenuBackground
    case ltrAccentBrand
    case ltrActionBlue20
    case ltrBackgroundPure
    case ltrBackgroundSheet
    case ltrSelectedTabLabel
}

struct LTRThemeColor: Sendable {
    let colorLTRHex: String
    let colorLTRAlpha: CGFloat

    init(_ hexLTRValue: String, alphaLTRValue: CGFloat = 1.0) {
        self.colorLTRHex = hexLTRValue
        self.colorLTRAlpha = alphaLTRValue
    }

    init(_ hexLTRValue: String, alpha: CGFloat) {
        self.colorLTRHex = hexLTRValue
        self.colorLTRAlpha = alpha
    }

    var colorLTRValue: Color {
        let cleanedLTRValue = colorLTRHex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
            .uppercased()
        var valueLTR: UInt64 = 0
        Scanner(string: cleanedLTRValue).scanHexInt64(&valueLTR)
        let redLTR: Double
        let greenLTR: Double
        let blueLTR: Double
        if cleanedLTRValue.count == 8 {
            redLTR = Double((valueLTR >> 24) & 0xFF) / 255
            greenLTR = Double((valueLTR >> 16) & 0xFF) / 255
            blueLTR = Double((valueLTR >> 8) & 0xFF) / 255
        } else {
            redLTR = Double((valueLTR >> 16) & 0xFF) / 255
            greenLTR = Double((valueLTR >> 8) & 0xFF) / 255
            blueLTR = Double(valueLTR & 0xFF) / 255
        }
        return Color(red: redLTR, green: greenLTR, blue: blueLTR, opacity: Double(colorLTRAlpha))
    }

    var uiColorLTRValue: UIColor {
        UIColor(colorLTRValue)
    }
}

enum LTRThemePalette {
    static func colorLTR(
        _ slotLTRValue: LTRSemanticColor,
        themeLTRValue: LTRThemeID,
        schemeLTRValue: ColorScheme,
        modernLTRValue: Bool
    ) -> LTRThemeColor {
        var colorLTRValue = defaultColorLTR(slotLTRValue, scheme: schemeLTRValue, modern: modernLTRValue)
        if themeLTRValue == .tangerineLTR {
            switch slotLTRValue {
            case .ltrAction, .ltrLabelDisabled, .ltrAccentBrand, .ltrStatusInfo, .ltrSelectedTabLabel:
                colorLTRValue = LTRThemeColor("FF8D28")
            case .ltrBackground:
                colorLTRValue = schemeLTRValue == .dark ? LTRThemeColor("FF9230") : LTRThemeColor("F2F2F7")
            case .ltrBgStop1:
                colorLTRValue = schemeLTRValue == .dark ? LTRThemeColor("341F0D") : LTRThemeColor("FAF0E8")
            case .ltrBgStop2:
                colorLTRValue = schemeLTRValue == .dark ? LTRThemeColor("120802") : LTRThemeColor("FAF7F5")
            default:
                break
            }
        }
        return colorLTRValue
    }

    private static func defaultColorLTR(
        _ slotLTRValue: LTRSemanticColor,
        scheme: ColorScheme,
        modern: Bool
    ) -> LTRThemeColor {
        let darkLTR = scheme == .dark
        switch slotLTRValue {
        case .ltrAction:
            return modern ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF") : LTRThemeColor(darkLTR ? "0091FF" : "0088FF")
        case .ltrActionBlue:
            return modern ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF") : LTRThemeColor(darkLTR ? "0091FF" : "0088FF")
        case .ltrActionGreen:
            return LTRThemeColor(darkLTR ? "30D158" : "34C759")
        case .ltrActionIndigo:
            return LTRThemeColor(darkLTR ? "6B5DFF" : "6155F5")
        case .ltrActionOrange:
            return modern ? LTRThemeColor(darkLTR ? "FF9F0A" : "FF9500") : LTRThemeColor(darkLTR ? "FF9230" : "FF8D28")
        case .ltrActionPurple:
            return modern ? LTRThemeColor(darkLTR ? "BF5AF2" : "AF52DE") : LTRThemeColor(darkLTR ? "DB34F2" : "CB30E0")
        case .ltrActionRed:
            return modern ? LTRThemeColor(darkLTR ? "FF453A" : "FF3B30") : LTRThemeColor(darkLTR ? "FF4245" : "FF383C")
        case .ltrLabelDisabled:
            return modern ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF") : LTRThemeColor(darkLTR ? "0091FF" : "0088FF")
        case .ltrLabelSecondary:
            return darkLTR ? LTRThemeColor("EBEBF5", alpha: 0.06) : LTRThemeColor("3C3C43", alpha: 0.18)
        case .ltrBackground:
            return darkLTR ? (modern ? LTRThemeColor("0A84FF") : LTRThemeColor("0091FF")) : LTRThemeColor("F2F2F7")
        case .ltrBackgroundQuaternary:
            return darkLTR ? LTRThemeColor("FFFFFF", alpha: 0.18) : LTRThemeColor("FFFFFF")
        case .ltrBackgroundSecondary:
            return darkLTR ? LTRThemeColor("FFFFFF", alpha: 0.08) : LTRThemeColor("FFFFFF")
        case .ltrBackgroundTertiary:
            return darkLTR ? LTRThemeColor("FFFFFF", alpha: 0.12) : LTRThemeColor("F2F2F7")
        case .ltrBgStop1:
            return LTRThemeColor(darkLTR ? "0D2034" : "FBFAFA")
        case .ltrBgStop2:
            return LTRThemeColor(darkLTR ? "0D2034" : "EFEFEF")
        case .ltrPrimaryFill:
            return darkLTR ? LTRThemeColor("FFFFFF", alpha: 0.28) : LTRThemeColor(modern ? "787880" : "787878")
        case .ltrQuaternaryFill:
            return darkLTR ? LTRThemeColor("FFFFFF", alpha: 0.06) : LTRThemeColor("787878", alpha: 0.08)
        case .ltrSecondaryFill:
            if darkLTR { return LTRThemeColor("FFFFFF", alpha: 0.06) }
            return modern ? LTRThemeColor("787880", alpha: 0.08) : LTRThemeColor("787878", alpha: 0.16)
        case .ltrSegmentedSelection:
            return LTRThemeColor(darkLTR ? "6C6C71" : "E5E5EA")
        case .ltrTertiaryFill:
            if darkLTR { return LTRThemeColor("FFFFFF") }
            return LTRThemeColor(modern ? "787880" : "767680", alpha: 0.12)
        case .ltrForegroundLabel:
            return LTRThemeColor("FFFFFF")
        case .ltrLabel:
            return LTRThemeColor("FFFFFF")
        case .ltrLabelQuaternary:
            return darkLTR ? LTRThemeColor("EBEBF5", alpha: 0.06) : LTRThemeColor("3C3C43", alpha: 0.18)
        case .ltrLabelTertiary:
            return darkLTR ? LTRThemeColor("EBEBF5", alpha: 0.06) : LTRThemeColor("3C3C43", alpha: 0.18)
        case .ltrOverlay:
            if modern {
                return darkLTR ? LTRThemeColor("EBEBF5", alpha: 0.06) : LTRThemeColor("FFFFFF", alpha: 0.18)
            }
            return darkLTR ? LTRThemeColor("121212", alpha: 0.56) : LTRThemeColor("29293A", alpha: 0.23)
        case .ltrSeparator:
            if darkLTR { return LTRThemeColor("FFFFFF", alpha: modern ? 0.06 : 0.56) }
            return LTRThemeColor("C6C6C8")
        case .ltrSeparatorNonOpaque:
            if modern { return LTRThemeColor("545456", alpha: darkLTR ? 0.06 : 0.3) }
            return LTRThemeColor("FFFFFF", alpha: darkLTR ? 0.17 : 1)
        case .ltrStatusError:
            return modern ? LTRThemeColor(darkLTR ? "FF453A" : "FF3B30") : LTRThemeColor(darkLTR ? "FF4245" : "FF383C")
        case .ltrStatusInfo:
            return modern ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF") : LTRThemeColor(darkLTR ? "0091FF" : "0088FF")
        case .ltrStatusSuccess:
            return LTRThemeColor(darkLTR ? "30D158" : "34C759")
        case .ltrStatusWarning:
            return LTRThemeColor(darkLTR ? (modern ? "FFD60A" : "FFD600") : "FFCC00")
        case .ltrContextMenuBackground:
            return LTRThemeColor(modern ? "505050" : "F3F3F3", alpha: 0.9)
        case .ltrAccentBrand:
            return modern ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF") : LTRThemeColor(darkLTR ? "0091FF" : "0088FF")
        case .ltrActionBlue20:
            return modern
                ? LTRThemeColor(darkLTR ? "0A84FF" : "007AFF", alpha: 0.2)
                : LTRThemeColor(darkLTR ? "0091FF" : "0088FF", alpha: 0.2)
        case .ltrBackgroundPure:
            return LTRThemeColor(darkLTR ? "1C1C1E" : "FFFFFF")
        case .ltrBackgroundSheet:
            return LTRThemeColor(darkLTR ? "1C1C1E" : "F2F2F7")
        case .ltrSelectedTabLabel:
            if modern && darkLTR { return LTRThemeColor("FFFFFF") }
            return LTRThemeColor("0088FF")
        }
    }
}

@MainActor
final class ThemeLTRStore: ObservableObject {
    @Published private(set) var themeLTRID: LTRThemeID
    @Published private(set) var appearanceLTRMode: LTRAppearanceMode
    @Published private(set) var hasChosenThemeLTR: Bool

    private let defaultsLTRValue: UserDefaults

    init(defaultsLTRValue: UserDefaults = .standard) {
        self.defaultsLTRValue = defaultsLTRValue
        let storedThemeLTR = defaultsLTRValue.string(forKey: "appThemeId").flatMap(LTRThemeID.init(rawValue:))
        let storedAppearanceLTR = defaultsLTRValue.string(forKey: "appAppearanceMode").flatMap(LTRAppearanceMode.init(rawValue:))
        self.themeLTRID = storedThemeLTR ?? .defaultLTR
        self.appearanceLTRMode = storedAppearanceLTR ?? .systemLTR
        self.hasChosenThemeLTR = defaultsLTRValue.bool(forKey: "hasUserChosenTheme")
    }

    var preferredColorSchemeLTR: ColorScheme? {
        switch appearanceLTRMode {
        case .systemLTR: return nil
        case .lightLTR: return .light
        case .darkLTR: return .dark
        }
    }

    var isModernOSLTR: Bool {
        if #available(iOS 26.0, *) { return true }
        return false
    }

    func colorLTR(_ slotLTRValue: LTRSemanticColor, schemeLTRValue: ColorScheme) -> Color {
        LTRThemePalette.colorLTR(
            slotLTRValue,
            themeLTRValue: themeLTRID,
            schemeLTRValue: schemeLTRValue,
            modernLTRValue: isModernOSLTR
        ).colorLTRValue
    }

    func uiColorLTR(_ slotLTRValue: LTRSemanticColor, schemeLTRValue: ColorScheme) -> UIColor {
        LTRThemePalette.colorLTR(
            slotLTRValue,
            themeLTRValue: themeLTRID,
            schemeLTRValue: schemeLTRValue,
            modernLTRValue: isModernOSLTR
        ).uiColorLTRValue
    }

    func selectLTR(themeLTRValue: LTRThemeID) {
        themeLTRID = themeLTRValue
        hasChosenThemeLTR = true
        defaultsLTRValue.set(themeLTRValue.rawValue, forKey: "appThemeId")
        defaultsLTRValue.set(true, forKey: "hasUserChosenTheme")
    }

    func selectLTR(appearanceLTRValue: LTRAppearanceMode) {
        appearanceLTRMode = appearanceLTRValue
        defaultsLTRValue.set(appearanceLTRValue.rawValue, forKey: "appAppearanceMode")
    }

    func backgroundGradientLTR(schemeLTRValue: ColorScheme) -> LinearGradient {
        LinearGradient(
            colors: [
                colorLTR(.ltrBgStop1, schemeLTRValue: schemeLTRValue),
                colorLTR(.ltrBgStop2, schemeLTRValue: schemeLTRValue)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
