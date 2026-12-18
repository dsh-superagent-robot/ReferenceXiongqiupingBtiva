// Architecture: MicrokernelModules
// Layer: Application

import SwiftUI
import UIKit

@main
struct ReferenceXiongqiupingBtivaApp: App {
    @StateObject private var appLTRModel = AppLTRModel()
    @StateObject private var themeLTRStore = ThemeLTRStore()
    @StateObject private var navigationLTRStore = NavigationLTRStore()
    @StateObject private var membershipLTRStore = MembershipLTRStore()
    @StateObject private var subscriptionLTRStore = SubscriptionLTRStore()

    var body: some Scene {
        WindowGroup {
            BootstrapLTRScreen()
                .environmentObject(appLTRModel)
                .environmentObject(themeLTRStore)
                .environmentObject(navigationLTRStore)
                .environmentObject(membershipLTRStore)
                .environmentObject(subscriptionLTRStore)
                .preferredColorScheme(themeLTRStore.preferredColorSchemeLTR)
                .onOpenURL { urlLTRValue in
                    navigationLTRStore.handleDeepLinkLTR(urlLTRValue)
                }
        }
    }
}
