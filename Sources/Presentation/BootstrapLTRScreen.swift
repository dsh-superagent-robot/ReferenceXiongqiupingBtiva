// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import StoreKit

struct BootstrapLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore

    @State private var onboardingCompletedLTR = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    @State private var showOnboardingLTR = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

    var body: some View {
        ZStack {
            LTRBackgroundView()
            if showOnboardingLTR {
                OnboardingLTRScreen(onFinishLTR: finishOnboardingLTR)
                    .transition(.opacity)
            } else {
                mainContentLTR
            }
        }
        .fullScreenCover(isPresented: paywallBindingLTR, onDismiss: {
            membershipLTR.paywallDidDismissLTR()
        }) {
            SubscriptionLTRScreen(
                sourceLTR: membershipLTR.paywallSourceLTR,
                showsCloseLTR: true,
                onCloseLTR: {
                    membershipLTR.dismissPaywallLTR()
                },
                onPurchasedLTR: {
                    membershipLTR.markPurchaseSucceededLTR()
                    membershipLTR.dismissPaywallLTR()
                }
            )
        }
        .onChange(of: subscriptionLTR.isProLTR) { newValueLTR in
            membershipLTR.syncProLTR(newValueLTR)
        }
        .onChange(of: navigationLTR.requestReviewLTR) { newValueLTR in
            guard newValueLTR else { return }
            requestReviewLTR()
            navigationLTR.requestReviewLTR = false
        }
        .onAppear {
            navigationLTR.presentKeyboardPaywallLTR = {
                membershipLTR.presentPaywallLTR(sourceLTRValue: "keyboard_limit")
            }
            navigationLTR.requestKeyboardPaywallLTR = {
                membershipLTR.presentPaywallLTR(sourceLTRValue: "keyboard_limit")
            }
        }
        .task {
            applyLaunchArgumentsLTR()
            await subscriptionLTR.loadLTR()
            membershipLTR.syncProLTR(subscriptionLTR.isProLTR)
            await appLTR.reloadRecentLTR()
            applyPendingIntentLTR()
        }
        .onReceive(NotificationCenter.default.publisher(for: .ltrIntentRequested)) { _ in
            applyPendingIntentLTR()
        }
        .alert("提示", isPresented: Binding(
            get: { navigationLTR.deepLinkErrorLTR != nil },
            set: { if !$0 { navigationLTR.deepLinkErrorLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(navigationLTR.deepLinkErrorLTR ?? "")
        }
    }

    private var paywallBindingLTR: Binding<Bool> {
        Binding(
            get: { membershipLTR.isPaywallPresentedLTR },
            set: { newValueLTR in
                if !newValueLTR { membershipLTR.dismissPaywallLTR() }
            }
        )
    }

    private var mainContentLTR: some View {
        ZStack(alignment: .leading) {
            NavigationStack(path: $navigationLTR.pathLTR) {
                HomeLTRScreen()
                    .navigationDestination(for: AppLTRRoute.self) { routeLTRValue in
                        destinationLTR(routeLTRValue)
                    }
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: .light))
            .zIndex(0)

            if navigationLTR.sidebarOpenLTR {
                Color.black.opacity(0.28)
                    .ignoresSafeArea()
                    .onTapGesture { navigationLTR.closeSidebarLTR() }
                    .transition(.opacity)
                    .zIndex(1)
                SidebarLTRScreen()
                    .frame(width: min(330, UIScreen.main.bounds.width * 0.84))
                    .transition(.move(edge: .leading))
                    .zIndex(2)
            }
        }
        .animation(.easeInOut(duration: 0.24), value: navigationLTR.sidebarOpenLTR)
    }

    @ViewBuilder
    private func destinationLTR(_ routeLTRValue: AppLTRRoute) -> some View {
        switch routeLTRValue {
        case .homeLTR:
            HomeLTRScreen()
        case .translateLTR:
            TranslateLTRScreen()
        case .cameraLTR:
            CameraLTRScreen()
        case .arLTR:
            ARLTRScreen()
        case .voiceLTR:
            VoiceLTRScreen()
        case .conversationLTR:
            ConversationLTRScreen()
        case .sharePlayLTR:
            FaceTimeTranslationLTRScreen()
        case .chatLTR:
            ChatLTRScreen()
        case .historyLTR:
            HistoryLTRScreen(initialFavoritesLTR: navigationLTR.historyFavoritesInitialLTR)
        case .settingsLTR:
            SettingsLTRScreen()
        case .offlineLTR:
            OfflinePacksLTRScreen()
        case .membershipLTR:
            MembershipLTRScreen()
        case .themeLTR:
            ThemeSettingsLTRScreen()
        case .iconLTR:
            IconSettingsLTRScreen()
        case .languageLTR:
            LanguageSettingsLTRScreen()
        case .modelLTR:
            ModelSettingsLTRScreen()
        case .siriLTR:
            SiriShortcutsLTRScreen()
        case .deviceLTR:
            DeviceDetailsLTRScreen()
        case .privacyLTR:
            PrivacyLTRScreen()
        case .moduleCatalogLTR:
            ModuleLTRWorkspace()
        case .readingLTR(let idLTRValue):
            ReadingModeLTRScreen(recordIDLTR: idLTRValue)
        }
    }

    private func finishOnboardingLTR() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        onboardingCompletedLTR = true
        withAnimation(.easeInOut(duration: 0.3)) {
            showOnboardingLTR = false
        }
        Task { await appLTR.reloadRecentLTR() }
    }

    private func applyLaunchArgumentsLTR() {
        #if DEBUG
        let argumentsLTR = ProcessInfo.processInfo.arguments
        if argumentsLTR.contains("-ltrShowPaywall") {
            membershipLTR.presentPaywallLTR(sourceLTRValue: "debug")
        }
        guard let indexLTR = argumentsLTR.firstIndex(of: "-ltrInitialRoute"), indexLTR + 1 < argumentsLTR.count else { return }
        switch argumentsLTR[indexLTR + 1] {
        case "translate": navigationLTR.navigateLTR(.translateLTR)
        case "camera": navigationLTR.navigateLTR(.cameraLTR)
        case "chat": navigationLTR.navigateLTR(.chatLTR)
        case "history": navigationLTR.navigateLTR(.historyLTR)
        case "settings": navigationLTR.navigateLTR(.settingsLTR)
        case "voice": navigationLTR.navigateLTR(.voiceLTR)
        case "conversation": navigationLTR.navigateLTR(.conversationLTR)
        case "offline": navigationLTR.navigateLTR(.offlineLTR)
        case "membership": navigationLTR.navigateLTR(.membershipLTR)
        case "moduleCatalog": navigationLTR.navigateLTR(.moduleCatalogLTR)
        case "icon": navigationLTR.navigateLTR(.iconLTR)
        case "theme": navigationLTR.navigateLTR(.themeLTR)
        case "language": navigationLTR.navigateLTR(.languageLTR)
        case "model": navigationLTR.navigateLTR(.modelLTR)
        case "privacy": navigationLTR.navigateLTR(.privacyLTR)
        case "device": navigationLTR.navigateLTR(.deviceLTR)
        case "siri": navigationLTR.navigateLTR(.siriLTR)
        case "shareplay": navigationLTR.navigateLTR(.sharePlayLTR)
        default: break
        }
        #endif
    }

    private func applyPendingIntentLTR() {
        guard let destinationLTR = AppLTRIntentCenter.sharedLTR.consumeLTR() else { return }
        switch destinationLTR {
        case "translate": navigationLTR.navigateLTR(.translateLTR)
        case "camera": navigationLTR.navigateLTR(.cameraLTR)
        case "conversation": navigationLTR.navigateLTR(.conversationLTR)
        case "history": navigationLTR.navigateLTR(.historyLTR)
        default: break
        }
    }

    private func requestReviewLTR() {
        if let sceneLTRValue = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: sceneLTRValue)
        }
    }
}
