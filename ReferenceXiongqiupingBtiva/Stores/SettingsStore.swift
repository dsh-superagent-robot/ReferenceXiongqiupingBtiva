import Foundation
import Combine

@MainActor
final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    private let defaults = UserDefaults.standard

    @Published var sourceLanguageCode: String {
        didSet { defaults.set(sourceLanguageCode, forKey: Keys.source) }
    }
    @Published var targetLanguageCode: String {
        didSet { defaults.set(targetLanguageCode, forKey: Keys.target) }
    }
    @Published var translationModel: String {
        didSet { defaults.set(translationModel, forKey: Keys.model) }
    }
    @Published var isAiContextualizationEnabled: Bool {
        didSet { defaults.set(isAiContextualizationEnabled, forKey: Keys.aiContext) }
    }
    @Published var isAiTransliterationEnabled: Bool {
        didSet { defaults.set(isAiTransliterationEnabled, forKey: Keys.aiTranslit) }
    }
    @Published var isAiVoicesEnabled: Bool {
        didSet { defaults.set(isAiVoicesEnabled, forKey: Keys.aiVoices) }
    }
    @Published var isAiTranslationsEnabled: Bool {
        didSet { defaults.set(isAiTranslationsEnabled, forKey: Keys.aiTranslations) }
    }
    @Published var transliteration: Bool {
        didSet { defaults.set(transliteration, forKey: Keys.transliteration) }
    }
    @Published var soundEffects: Bool {
        didSet { defaults.set(soundEffects, forKey: Keys.soundEffects) }
    }
    @Published var notificationsEnabled: Bool {
        didSet { defaults.set(notificationsEnabled, forKey: Keys.notifications) }
    }
    @Published var personalizedAds: Bool {
        didSet { defaults.set(personalizedAds, forKey: Keys.ads) }
    }
    @Published var shareAnalytics: Bool {
        didSet { defaults.set(shareAnalytics, forKey: Keys.analytics) }
    }
    @Published var sharePerformance: Bool {
        didSet { defaults.set(sharePerformance, forKey: Keys.performance) }
    }
    @Published var isOnDeviceTranslationEnabled: Bool {
        didSet { defaults.set(isOnDeviceTranslationEnabled, forKey: Keys.onDevice) }
    }
    @Published var shouldShowSuggestions: Bool {
        didSet { defaults.set(shouldShowSuggestions, forKey: Keys.suggestions) }
    }
    @Published var conversationMode: String {
        didSet { defaults.set(conversationMode, forKey: Keys.conversationMode) }
    }
    @Published var speechSpeed: Double {
        didSet { defaults.set(speechSpeed, forKey: Keys.speechSpeed) }
    }
    @Published var voiceGender: String {
        didSet { defaults.set(voiceGender, forKey: Keys.voiceGender) }
    }
    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }
    @Published var hasSeenWelcomePaywall: Bool {
        didSet { defaults.set(hasSeenWelcomePaywall, forKey: Keys.welcomePaywall) }
    }
    @Published var selectedAlternateIcon: String {
        didSet { defaults.set(selectedAlternateIcon, forKey: Keys.appIcon) }
    }
    @Published var downloadedLanguages: Set<String> {
        didSet { defaults.set(Array(downloadedLanguages), forKey: Keys.downloaded) }
    }
    @Published var newsSources: [String] {
        didSet { defaults.set(newsSources, forKey: Keys.newsSources) }
    }
    @Published var newsLanguageCode: String {
        didSet { defaults.set(newsLanguageCode, forKey: Keys.newsLanguage) }
    }
    @Published var hasRatedApp: Bool {
        didSet { defaults.set(hasRatedApp, forKey: Keys.rated) }
    }
    @Published var translationCount: Int {
        didSet { defaults.set(translationCount, forKey: Keys.translationCount) }
    }

    private enum Keys {
        static let source = "sourceLanguageCode"
        static let target = "targetLanguageCode"
        static let model = "translationModel"
        static let aiContext = "isAiContextualizationEnabled"
        static let aiTranslit = "isAiTransliterationEnabled"
        static let aiVoices = "isAiVoicesEnabled"
        static let aiTranslations = "isAiTranslationsEnabled"
        static let transliteration = "transliteration"
        static let soundEffects = "soundEffects"
        static let notifications = "pushNotificationsEnabled"
        static let ads = "personalizedAdsEnabled"
        static let analytics = "shareAnalyticsEnabled"
        static let performance = "sharePerformanceEnabled"
        static let onDevice = "isOnDeviceTranslationEnabled"
        static let suggestions = "shouldShowSuggestions"
        static let conversationMode = "AirVoiceTrasnlation.voiceSelectedMode"
        static let speechSpeed = "speechSpeed"
        static let voiceGender = "voiceGender"
        static let onboarding = "hasCompletedOnboarding"
        static let welcomePaywall = "welcomePaywallPresented"
        static let appIcon = "selectedAlternateAppIcon"
        static let downloaded = "downloadedLanguageCodes"
        static let newsSources = "AirNewsSourcesKey#"
        static let newsLanguage = "newsLanguageCode"
        static let rated = "hasRatedApp"
        static let translationCount = "completedTranslationCount"
    }

    private init() {
        sourceLanguageCode = defaults.string(forKey: Keys.source) ?? AppLanguage.autoCode
        targetLanguageCode = defaults.string(forKey: Keys.target) ?? "zh"
        translationModel = defaults.string(forKey: Keys.model) ?? "standard"
        isAiContextualizationEnabled = defaults.object(forKey: Keys.aiContext) as? Bool ?? true
        isAiTransliterationEnabled = defaults.object(forKey: Keys.aiTranslit) as? Bool ?? true
        isAiVoicesEnabled = defaults.object(forKey: Keys.aiVoices) as? Bool ?? true
        isAiTranslationsEnabled = defaults.object(forKey: Keys.aiTranslations) as? Bool ?? true
        transliteration = defaults.object(forKey: Keys.transliteration) as? Bool ?? false
        soundEffects = defaults.object(forKey: Keys.soundEffects) as? Bool ?? true
        notificationsEnabled = defaults.object(forKey: Keys.notifications) as? Bool ?? false
        personalizedAds = defaults.object(forKey: Keys.ads) as? Bool ?? false
        shareAnalytics = defaults.object(forKey: Keys.analytics) as? Bool ?? false
        sharePerformance = defaults.object(forKey: Keys.performance) as? Bool ?? false
        isOnDeviceTranslationEnabled = defaults.object(forKey: Keys.onDevice) as? Bool ?? true
        shouldShowSuggestions = defaults.object(forKey: Keys.suggestions) as? Bool ?? true
        conversationMode = defaults.string(forKey: Keys.conversationMode) ?? "handsfree"
        speechSpeed = defaults.object(forKey: Keys.speechSpeed) as? Double ?? 50
        voiceGender = defaults.string(forKey: Keys.voiceGender) ?? "female"
        hasCompletedOnboarding = defaults.object(forKey: Keys.onboarding) as? Bool ?? false
        hasSeenWelcomePaywall = defaults.object(forKey: Keys.welcomePaywall) as? Bool ?? false
        selectedAlternateIcon = defaults.string(forKey: Keys.appIcon) ?? ""
        downloadedLanguages = Set(defaults.stringArray(forKey: Keys.downloaded) ?? [])
        newsSources = defaults.stringArray(forKey: Keys.newsSources) ?? []
        newsLanguageCode = defaults.string(forKey: Keys.newsLanguage) ?? "en"
        hasRatedApp = defaults.object(forKey: Keys.rated) as? Bool ?? false
        translationCount = defaults.object(forKey: Keys.translationCount) as? Int ?? 0

        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-resetOnboarding") {
            hasCompletedOnboarding = false
            hasSeenWelcomePaywall = false
        }
        if arguments.contains("-skipOnboarding") {
            hasCompletedOnboarding = true
        }
        if arguments.contains("-resetUsage") {
            UserDefaults.standard.removeObject(forKey: "usageDailyCounts")
            UserDefaults.standard.removeObject(forKey: "usageDayStamp")
        }
        if arguments.contains("-testLanguages") {
            sourceLanguageCode = AppLanguage.autoCode
            targetLanguageCode = "zh"
        }
        if arguments.contains("-resetConversationMode") {
            UserDefaults.standard.removeObject(forKey: "conversationModeChosen")
            UserDefaults.standard.removeObject(forKey: "AirVoiceTrasnlation.feedbackAppeared")
        }
        if arguments.contains("-resetNewsSources") {
            newsSources = []
        }
    }

    var sourceLanguage: AppLanguage {
        LanguageCatalog.language(for: sourceLanguageCode)
    }

    var targetLanguage: AppLanguage {
        LanguageCatalog.language(for: targetLanguageCode)
    }

    func swapLanguages() {
        guard !sourceLanguage.isAuto else {
            // 自动检测无法直接交换，退化为目标语言 → 常用外语
            let fallback = targetLanguage.code == "en" ? "zh" : "en"
            sourceLanguageCode = targetLanguage.code
            targetLanguageCode = fallback
            return
        }
        let oldSource = sourceLanguageCode
        sourceLanguageCode = targetLanguageCode
        targetLanguageCode = oldSource
    }

    // 音译开关的单项联动：普通音译关闭时同时关闭 AI 音译；开启 AI 音译时打开普通音译。
    func setTransliteration(_ value: Bool) {
        transliteration = value
        if !value { isAiTransliterationEnabled = false }
    }

    func setAiTransliteration(_ value: Bool) {
        isAiTransliterationEnabled = value
        if value { transliteration = true }
    }

    func markTranslationCompleted() {
        translationCount += 1
    }

    func clearDownloadedLanguages() {
        downloadedLanguages.removeAll()
    }
}

// MARK: - 翻译模型

struct TranslationModelOption: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let isPremium: Bool
}

enum TranslationModels {
    static let all: [TranslationModelOption] = [
        TranslationModelOption(id: "standard", title: "标准翻译", subtitle: "本地词典引擎，离线也可使用", icon: "globe.asia.australia.fill", isPremium: false),
        TranslationModelOption(id: "enhanced", title: "增强翻译", subtitle: "更自然的表达，需要订阅", icon: "sparkles", isPremium: true),
        TranslationModelOption(id: "contextual", title: "语境优先", subtitle: "结合上下文生成译文，需要订阅", icon: "text.bubble.fill", isPremium: true)
    ]

    static func model(id: String) -> TranslationModelOption {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
