import SwiftUI

@main
struct ReferenceXiongqiupingBtivaApp: App {
    @StateObject private var router = AppRouter.shared
    @StateObject private var theme = ThemeManager.shared
    @StateObject private var settings = SettingsStore.shared
    @StateObject private var store = TranslationStore.shared
    @StateObject private var subscriptions = SubscriptionManager.shared
    @StateObject private var usage = UsageLimiter.shared
    @StateObject private var network = NetworkMonitor.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .environmentObject(theme)
                .environmentObject(settings)
                .environmentObject(store)
                .environmentObject(subscriptions)
                .environmentObject(usage)
                .environmentObject(network)
                .preferredColorScheme(theme.forcedColorScheme)
                .onOpenURL { url in
                    router.handle(url: url)
                }
                .toastOverlay()
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var theme: ThemeManager
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var store: TranslationStore
    @EnvironmentObject private var subscriptions: SubscriptionManager
    @EnvironmentObject private var usage: UsageLimiter

    @State private var didBootstrap = false

    var body: some View {
        ZStack {
            AppBackground()

            featureContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if router.isMenuOpen {
                SideMenuView()
                    .environmentObject(router)
                    .transition(.opacity)
            }

            if !settings.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(router)
                    .environmentObject(theme)
                    .environmentObject(settings)
                    .environmentObject(subscriptions)
                    .transition(.opacity)
                    .zIndex(80)
            }
        }
        .fullScreenCover(item: $router.paywall) { context in
            PaywallView(context: context)
                .environmentObject(theme)
                .environmentObject(subscriptions)
                .environmentObject(settings)
        }
        .fullScreenCover(item: $router.readingRequest) { request in
            ReadingModeView(recordID: request.recordID)
                .environmentObject(theme)
                .environmentObject(store)
        }
        .sheet(item: $router.languagePicker) { context in
            LanguagePickerView(mode: context.mode)
                .environmentObject(theme)
                .environmentObject(settings)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .sheet(isPresented: $router.showKeyboardGuide) {
            KeyboardGuideView()
                .environmentObject(theme)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .onAppear(perform: bootstrap)
    }

    @ViewBuilder
    private var featureContent: some View {
        switch router.feature {
        case .home:
            HomeView()
        case .translate:
            TranslateView()
        case .camera:
            CameraView()
        case .ar:
            ARTranslationView()
        case .conversation:
            ConversationView()
        case .chat:
            ChatView()
        case .news:
            NewsView()
        case .history:
            HistoryView(initialFavorites: false)
        case .favorites:
            HistoryView(initialFavorites: true)
        case .settings:
            SettingsView()
        }
    }

    private func bootstrap() {
        guard !didBootstrap else { return }
        didBootstrap = true
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-openFeature"), index + 1 < arguments.count,
           let feature = AppFeature(rawValue: arguments[index + 1]) {
            router.feature = feature
        }
        if arguments.contains("-skipOnboarding") {
            settings.hasCompletedOnboarding = true
        }
        if arguments.contains("-seedDemoData") {
            store.seedDemoDataIfNeeded()
        }
        if arguments.contains("-forceOffline") {
            ToastCenter.shared.show("已切换为离线演示", icon: "wifi.slash", color: .orange)
        }
        if arguments.contains("-prefillTranslation") {
            TranslationViewModel.shared.fill("Hello, how are you?")
            Task { await TranslationViewModel.shared.translate() }
        }
    }
}
