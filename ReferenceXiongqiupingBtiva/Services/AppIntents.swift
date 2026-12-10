import AppIntents
import Foundation

struct OpenTextTranslationIntent: AppIntent {
    static var title: LocalizedStringResource = "文本翻译"
    static var description = IntentDescription("打开文本翻译页面，输入或粘贴要翻译的内容。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.open(.translate)
        return .result()
    }
}

struct OpenCameraTranslationIntent: AppIntent {
    static var title: LocalizedStringResource = "拍照翻译"
    static var description = IntentDescription("打开相机取景页，拍摄需要翻译的文字。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.open(.camera)
        return .result()
    }
}

struct OpenConversationTranslationIntent: AppIntent {
    static var title: LocalizedStringResource = "对话翻译"
    static var description = IntentDescription("打开双向对话翻译，进行面对面的跨语言交流。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.open(.conversation)
        return .result()
    }
}

struct OpenTranslationHistoryIntent: AppIntent {
    static var title: LocalizedStringResource = "翻译历史"
    static var description = IntentDescription("查看保存在本机的翻译历史与收藏。")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.historyInitialTab = 0
        AppRouter.shared.open(.history)
        return .result()
    }
}

struct LiveTranslationShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenTextTranslationIntent(),
            phrases: ["用\(.applicationName)翻译文字"],
            shortTitle: "文本翻译",
            systemImageName: "text.alignleft"
        )
        AppShortcut(
            intent: OpenCameraTranslationIntent(),
            phrases: ["用\(.applicationName)拍照翻译"],
            shortTitle: "拍照翻译",
            systemImageName: "camera.fill"
        )
        AppShortcut(
            intent: OpenConversationTranslationIntent(),
            phrases: ["用\(.applicationName)开始对话翻译"],
            shortTitle: "对话翻译",
            systemImageName: "bubble.left.and.bubble.right.fill"
        )
        AppShortcut(
            intent: OpenTranslationHistoryIntent(),
            phrases: ["用\(.applicationName)查看翻译历史"],
            shortTitle: "翻译历史",
            systemImageName: "clock.arrow.circlepath"
        )
    }
}
