// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import SwiftUI

enum AppLTRRoute: Hashable {
    case homeLTR
    case translateLTR
    case cameraLTR
    case arLTR
    case voiceLTR
    case conversationLTR
    case sharePlayLTR
    case chatLTR
    case historyLTR
    case settingsLTR
    case offlineLTR
    case membershipLTR
    case themeLTR
    case iconLTR
    case languageLTR
    case modelLTR
    case siriLTR
    case deviceLTR
    case privacyLTR
    case moduleCatalogLTR
    case readingLTR(UUID)
}

enum SidebarLTRItem: String, CaseIterable, Identifiable {
    case homeLTR
    case translateLTR
    case cameraLTR
    case chatLTR
    case historyLTR
    case voiceLTR
    case conversationLTR
    case sharePlayLTR
    case arLTR
    case offlineLTR
    case moduleCatalogLTR
    case settingsLTR
    case membershipLTR

    var id: String { rawValue }

    var titleLTR: String {
        switch self {
        case .homeLTR: return "首页"
        case .translateLTR: return "翻译"
        case .cameraLTR: return "相机"
        case .chatLTR: return "AI 对话"
        case .historyLTR: return "历史与收藏"
        case .voiceLTR: return "语音翻译"
        case .conversationLTR: return "对话翻译"
        case .sharePlayLTR: return "通话翻译"
        case .arLTR: return "实时翻译"
        case .offlineLTR: return "离线语言包"
        case .moduleCatalogLTR: return "功能目录"
        case .settingsLTR: return "设置"
        case .membershipLTR: return "会员中心"
        }
    }

    var symbolLTR: String {
        switch self {
        case .homeLTR: return "house.fill"
        case .translateLTR: return "character.bubble.fill"
        case .cameraLTR: return "camera.viewfinder"
        case .chatLTR: return "bubble.left.and.bubble.right.fill"
        case .historyLTR: return "clock.arrow.circlepath"
        case .voiceLTR: return "waveform"
        case .conversationLTR: return "person.2.wave.2.fill"
        case .sharePlayLTR: return "shareplay"
        case .arLTR: return "viewfinder.circle.fill"
        case .offlineLTR: return "arrow.down.circle.fill"
        case .moduleCatalogLTR: return "square.grid.2x2.fill"
        case .settingsLTR: return "gearshape.fill"
        case .membershipLTR: return "crown.fill"
        }
    }

    var routeLTR: AppLTRRoute? {
        switch self {
        case .homeLTR: return .homeLTR
        case .translateLTR: return .translateLTR
        case .cameraLTR: return .cameraLTR
        case .chatLTR: return .chatLTR
        case .historyLTR: return .historyLTR
        case .voiceLTR: return .voiceLTR
        case .conversationLTR: return .conversationLTR
        case .sharePlayLTR: return .sharePlayLTR
        case .arLTR: return .arLTR
        case .offlineLTR: return .offlineLTR
        case .moduleCatalogLTR: return .moduleCatalogLTR
        case .settingsLTR: return .settingsLTR
        case .membershipLTR: return .membershipLTR
        }
    }
}

@MainActor
final class NavigationLTRStore: ObservableObject {
    @Published var pathLTR: [AppLTRRoute] = []
    @Published var sidebarOpenLTR = false
    @Published var selectedLTR: SidebarLTRItem = .homeLTR
    @Published var deepLinkErrorLTR: String?
    @Published var historyFavoritesInitialLTR = false
    @Published var requestReviewLTR = false

    var currentRouteLTR: AppLTRRoute? { pathLTR.last }

    func navigateLTR(_ routeLTRValue: AppLTRRoute, replaceLTR: Bool = true) {
        sidebarOpenLTR = false
        deepLinkErrorLTR = nil
        if routeLTRValue == .homeLTR {
            pathLTR = []
        } else if replaceLTR {
            pathLTR = [routeLTRValue]
        } else {
            pathLTR.append(routeLTRValue)
        }
        updateSelectedLTR(forLTR: routeLTRValue)
    }

    func pushLTR(_ routeLTRValue: AppLTRRoute) {
        pathLTR.append(routeLTRValue)
    }

    func popLTR() {
        guard !pathLTR.isEmpty else { return }
        pathLTR.removeLast()
        if let lastLTRValue = pathLTR.last {
            updateSelectedLTR(forLTR: lastLTRValue)
        } else {
            selectedLTR = .homeLTR
        }
    }

    func goHomeLTR() {
        pathLTR = []
        selectedLTR = .homeLTR
        sidebarOpenLTR = false
    }

    func openSidebarLTR() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            sidebarOpenLTR = true
        }
    }

    func closeSidebarLTR() {
        withAnimation(.easeInOut(duration: 0.22)) {
            sidebarOpenLTR = false
        }
    }

    func selectSidebarLTR(_ itemLTRValue: SidebarLTRItem) {
        selectedLTR = itemLTRValue
        if let routeLTRValue = itemLTRValue.routeLTR {
            navigateLTR(routeLTRValue)
        }
    }

    func handleDeepLinkLTR(_ urlLTRValue: URL) {
        let schemeLTRValue = urlLTRValue.scheme?.lowercased() ?? ""
        let hostLTRValue = urlLTRValue.host?.lowercased() ?? ""
        let pathLTRValue = urlLTRValue.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")).lowercased()
        if schemeLTRValue == "refxtranslatekeyboard" {
            if hostLTRValue == "keyboard.full.access" || pathLTRValue == "keyboard.full.access" {
                openSystemSettingsLTR()
            } else if hostLTRValue == "keyboard" || pathLTRValue == "keyboard" {
                selectedLTR = .membershipLTR
                presentKeyboardPaywallLTR?()
            } else {
                deepLinkErrorLTR = "暂不支持此链接"
            }
            return
        }
        guard schemeLTRValue == "refxtranslate" else {
            deepLinkErrorLTR = "暂不支持此链接"
            return
        }
        let targetLTRValue = hostLTRValue.isEmpty ? pathLTRValue : hostLTRValue
        switch targetLTRValue {
        case "home":
            goHomeLTR()
        case "translate":
            navigateLTR(.translateLTR)
        case "camera":
            navigateLTR(.cameraLTR)
        case "speech":
            navigateLTR(.voiceLTR)
        case "translation":
            historyFavoritesInitialLTR = false
            navigateLTR(.historyLTR)
        case "favorites":
            historyFavoritesInitialLTR = true
            navigateLTR(.historyLTR)
        case "openrateapp":
            requestReviewLTR = true
        case "keyboard/settings/fullaccess":
            openSystemSettingsLTR()
        case "keyboardpaywall":
            requestKeyboardPaywallLTR?()
        case "lswtranslationdetails", "lswnohistory", "lswnofavorites":
            deepLinkErrorLTR = "该链接仅用于小组件入口"
        default:
            deepLinkErrorLTR = "暂不支持此链接"
        }
    }

    var requestKeyboardPaywallLTR: (() -> Void)?
    var presentKeyboardPaywallLTR: (() -> Void)?

    private func openSystemSettingsLTR() {
        guard let urlLTRValue = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(urlLTRValue)
    }

    private func updateSelectedLTR(forLTR routeLTRValue: AppLTRRoute) {
        switch routeLTRValue {
        case .homeLTR: selectedLTR = .homeLTR
        case .translateLTR: selectedLTR = .translateLTR
        case .cameraLTR: selectedLTR = .cameraLTR
        case .arLTR: selectedLTR = .arLTR
        case .voiceLTR: selectedLTR = .voiceLTR
        case .conversationLTR: selectedLTR = .conversationLTR
        case .sharePlayLTR: selectedLTR = .conversationLTR
        case .chatLTR: selectedLTR = .chatLTR
        case .historyLTR, .readingLTR: selectedLTR = .historyLTR
        case .settingsLTR, .themeLTR, .iconLTR, .languageLTR, .modelLTR, .siriLTR, .deviceLTR, .privacyLTR:
            selectedLTR = .settingsLTR
        case .offlineLTR: selectedLTR = .offlineLTR
        case .membershipLTR: selectedLTR = .membershipLTR
        case .moduleCatalogLTR: selectedLTR = .moduleCatalogLTR
        }
    }
}
