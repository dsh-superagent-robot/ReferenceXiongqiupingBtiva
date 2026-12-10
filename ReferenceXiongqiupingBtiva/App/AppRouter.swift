import SwiftUI
import Foundation

enum AppFeature: String, CaseIterable, Identifiable {
    case home
    case translate
    case camera
    case ar
    case conversation
    case chat
    case news
    case history
    case favorites
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "首页"
        case .translate: return "翻译"
        case .camera: return "拍照翻译"
        case .ar: return "AR 翻译"
        case .conversation: return "对话翻译"
        case .chat: return "AI 助手"
        case .news: return "新闻阅读"
        case .history: return "历史记录"
        case .favorites: return "收藏"
        case .settings: return "设置"
        }
    }

    var menuTitle: String {
        switch self {
        case .home: return "首页"
        case .translate: return "翻译"
        case .camera: return "相机"
        case .ar: return "AR 翻译"
        case .conversation: return "对话"
        case .chat: return "AI 助手"
        case .news: return "新闻"
        case .history: return "历史"
        case .favorites: return "收藏"
        case .settings: return "设置"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .translate: return "character.bubble.fill"
        case .camera: return "camera.fill"
        case .ar: return "arkit"
        case .conversation: return "bubble.left.and.bubble.right.fill"
        case .chat: return "sparkles"
        case .news: return "newspaper.fill"
        case .history: return "clock.arrow.circlepath"
        case .favorites: return "star.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var isImmersive: Bool {
        switch self {
        case .camera, .ar, .conversation: return true
        default: return false
        }
    }

    static let sections: [(title: String, items: [AppFeature])] = [
        ("主要", [.home, .translate, .chat]),
        ("工具", [.camera, .ar, .conversation]),
        ("内容", [.news, .history, .favorites]),
        ("其他", [.settings])
    ]
}

enum LanguagePickerMode: String, Identifiable {
    case source
    case target
    var id: String { rawValue }
    var title: String { self == .source ? "选择源语言" : "选择目标语言" }
}

struct LanguagePickerContext: Identifiable {
    let id = UUID()
    let mode: LanguagePickerMode
}

struct ReadingRequest: Identifiable {
    let id = UUID()
    let recordID: String
}

struct PaywallContext: Identifiable {
    let id = UUID()
    let source: String
    let headline: String
    let message: String?
}

@MainActor
final class AppRouter: ObservableObject {
    static let shared = AppRouter()

    @Published var feature: AppFeature = .home
    @Published var isMenuOpen = false
    @Published var languagePicker: LanguagePickerContext?
    @Published var readingRequest: ReadingRequest?
    @Published var paywall: PaywallContext?
    @Published var showOnboarding = false
    @Published var showKeyboardGuide = false
    @Published var translateAutoStartVoice = false
    @Published var historyInitialTab = 0

    private init() {}

    func open(_ feature: AppFeature) {
        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
            self.feature = feature
            isMenuOpen = false
        }
    }

    func presentLanguagePicker(_ mode: LanguagePickerMode) {
        languagePicker = LanguagePickerContext(mode: mode)
    }

    func presentPaywall(source: String, headline: String, message: String? = nil) {
        paywall = PaywallContext(source: source, headline: headline, message: message)
    }

    func presentUsagePaywall(_ feature: UsageFeature) {
        presentPaywall(
            source: feature.rawValue,
            headline: feature.paywallTitle,
            message: "免费额度每天 0 点重置。开通会员后可无限使用全部 AI 能力。"
        )
    }

    func openReading(recordID: String) {
        readingRequest = ReadingRequest(recordID: recordID)
    }

    func handle(url: URL) {
        guard let scheme = url.scheme?.lowercased(), ["referencexqp", "livetranslate"].contains(scheme) else { return }
        let host = (url.host ?? "").lowercased()
        let path = url.path.lowercased()
        let target = host.isEmpty ? path.replacingOccurrences(of: "/", with: "") : host

        switch target {
        case "home":
            open(.home)
        case "translate":
            open(.translate)
        case "translation", "history":
            historyInitialTab = 0
            open(.history)
        case "favorites":
            historyInitialTab = 1
            open(.favorites)
        case "camera":
            open(.camera)
        case "ar":
            open(.ar)
        case "speech":
            open(.translate)
            translateAutoStartVoice = true
        case "conversation":
            open(.conversation)
        case "chat":
            open(.chat)
        case "news":
            open(.news)
        case "settings":
            open(.settings)
        case "keyboardpaywall", "keyboard/settings/fullaccess":
            open(.settings)
            showKeyboardGuide = true
        case "openrateapp":
            RateAppHelper.requestReview()
        case "reading":
            if let id = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "id" })?.value {
                openReading(recordID: id)
            }
        default:
            ToastCenter.shared.show("暂不支持这个链接", icon: "link.badge.plus", color: .orange)
        }
    }
}

import StoreKit

enum RateAppHelper {
    static func requestReview() {
        if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}
