import SwiftUI

@main
struct LiveTranslationWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchRootView()
        }
    }
}

struct WatchRootView: View {
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            WatchTranslateView()
                .tag(0)
            WatchLanguagesView()
                .tag(1)
        }
    }
}
