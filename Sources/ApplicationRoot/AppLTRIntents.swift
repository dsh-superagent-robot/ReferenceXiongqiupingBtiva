// Architecture: MicrokernelModules
// Layer: Application

import Foundation
import AppIntents

extension Notification.Name {
    static let ltrIntentRequested = Notification.Name("ltrIntentRequested")
}

@MainActor
final class AppLTRIntentCenter {
    static let sharedLTR = AppLTRIntentCenter()
    private init() {}

    func requestLTR(_ destinationLTR: String) {
        UserDefaults.standard.set(destinationLTR, forKey: "ltrPendingIntent")
        NotificationCenter.default.post(name: .ltrIntentRequested, object: nil)
    }

    func consumeLTR() -> String? {
        let valueLTR = UserDefaults.standard.string(forKey: "ltrPendingIntent")
        UserDefaults.standard.removeObject(forKey: "ltrPendingIntent")
        return valueLTR
    }
}

struct TextTranslationIntentLTR: AppIntent {
    static let title: LocalizedStringResource = "文本翻译"
    static let description = IntentDescription("打开文本翻译，输入文字即可翻译。")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppLTRIntentCenter.sharedLTR.requestLTR("translate")
        return .result()
    }
}

struct CameraTranslationIntentLTR: AppIntent {
    static let title: LocalizedStringResource = "相机翻译"
    static let description = IntentDescription("打开相机，拍照翻译画面中的文字。")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppLTRIntentCenter.sharedLTR.requestLTR("camera")
        return .result()
    }
}

struct ConversationTranslationIntentLTR: AppIntent {
    static let title: LocalizedStringResource = "对话翻译"
    static let description = IntentDescription("打开双语对话翻译，面对面交流。")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppLTRIntentCenter.sharedLTR.requestLTR("conversation")
        return .result()
    }
}

struct HistoryTranslationIntentLTR: AppIntent {
    static let title: LocalizedStringResource = "翻译历史"
    static let description = IntentDescription("打开翻译历史与收藏。")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await AppLTRIntentCenter.sharedLTR.requestLTR("history")
        return .result()
    }
}

struct ReferenceXiongqiupingBtivaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TextTranslationIntentLTR(),
            phrases: [
                "用\(.applicationName)翻译文字",
                "打开\(.applicationName)文本翻译"
            ],
            shortTitle: "文本翻译",
            systemImageName: "character.bubble"
        )
        AppShortcut(
            intent: CameraTranslationIntentLTR(),
            phrases: [
                "用\(.applicationName)拍译",
                "打开\(.applicationName)相机翻译"
            ],
            shortTitle: "相机翻译",
            systemImageName: "camera.viewfinder"
        )
        AppShortcut(
            intent: ConversationTranslationIntentLTR(),
            phrases: [
                "用\(.applicationName)开始对话翻译",
                "打开\(.applicationName)对话翻译"
            ],
            shortTitle: "对话翻译",
            systemImageName: "person.2.wave.2"
        )
        AppShortcut(
            intent: HistoryTranslationIntentLTR(),
            phrases: [
                "查看\(.applicationName)翻译历史",
                "打开\(.applicationName)收藏"
            ],
            shortTitle: "翻译历史",
            systemImageName: "clock.arrow.circlepath"
        )
    }
}
