import Foundation
import Combine
import UIKit

enum TranslationState: String, CaseIterable {
    case empty
    case writing
    case translating
    case regeneratingTranslation
    case translated
    case regeneratedTranslation
    case translationOverride
    case failed
    case speaking
    case sourceAndTargetLanguagesAreEqual
    case inconsistentState
    case emptyTranslation
    case timeout

    var isBusy: Bool {
        self == .translating || self == .regeneratingTranslation
    }

    var label: String {
        switch self {
        case .empty: return "等待输入"
        case .writing: return "正在编辑"
        case .translating: return "正在翻译"
        case .regeneratingTranslation: return "正在重新生成"
        case .translated: return "翻译完成"
        case .regeneratedTranslation: return "已重新生成"
        case .translationOverride: return "已使用备选译法"
        case .failed: return "翻译失败"
        case .speaking: return "正在朗读"
        case .sourceAndTargetLanguagesAreEqual: return "语言相同"
        case .inconsistentState: return "状态异常"
        case .emptyTranslation: return "译文为空"
        case .timeout: return "翻译超时"
        }
    }
}

@MainActor
final class TranslationViewModel: ObservableObject {
    static let shared = TranslationViewModel()

    @Published var sourceText: String = "" {
        didSet {
            guard sourceText != oldValue else { return }
            if sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if state != .translating { state = .empty }
            } else if !state.isBusy {
                state = .writing
            }
            errorMessage = nil
        }
    }
    @Published private(set) var state: TranslationState = .empty
    @Published private(set) var resultText: String = ""
    @Published private(set) var transliteration: String = ""
    @Published private(set) var detectedLanguage: AppLanguage?
    @Published private(set) var resultLanguage: AppLanguage?
    @Published private(set) var provider: String = ""
    @Published private(set) var contextItems: [ContextInfoItem] = []
    @Published private(set) var isContextLoading = false
    @Published private(set) var contextLimitReached = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var currentRecordID: String?
    @Published private(set) var isFavorite = false
    @Published private(set) var alternativeText: String?
    @Published var showingAlternative = false
    @Published private(set) var feedback: Int = 0
    @Published private(set) var lastTranslatedAt: Date?
    @Published private(set) var translationCount = 0

    private let translator = LocalTranslationService.shared
    private let contextService = ContextInfoService.shared
    private let store = TranslationStore.shared
    private let settings = SettingsStore.shared
    private let usage = UsageLimiter.shared
    private var contextSnapshot: (sourceText: String, output: TranslationOutput, source: AppLanguage, target: AppLanguage)?

    private init() {}

    var sourceLanguage: AppLanguage {
        if settings.sourceLanguage.isAuto, let detected = detectedLanguage, state == .translated || state == .regeneratedTranslation || state == .translationOverride {
            return detected
        }
        return settings.sourceLanguage
    }

    var targetLanguage: AppLanguage { settings.targetLanguage }

    var showTransliteration: Bool {
        !transliteration.isEmpty && (settings.isAiTransliterationEnabled || settings.transliteration)
    }

    var visibleContextItems: [ContextInfoItem] {
        // 默认展示词典、同义词、例句；含义与语气在「展开全部」后展示
        let defaults = contextItems.filter { ["词典", "同义词", "例句"].contains($0.category) }
        return defaults.isEmpty ? Array(contextItems.prefix(3)) : defaults
    }

    var extraContextItems: [ContextInfoItem] {
        contextItems.filter { !["词典", "同义词", "例句"].contains($0.category) }
    }

    var canShare: Bool { !resultText.isEmpty }

    func translate() async {
        let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .empty
            return
        }
        let source = settings.sourceLanguage
        let target = settings.targetLanguage
        if !source.isAuto, source.code == target.code {
            state = .sourceAndTargetLanguagesAreEqual
            errorMessage = "源语言与目标语言相同，换一种语言再试试。"
            return
        }

        state = .translating
        errorMessage = nil
        contextItems = []
        contextLimitReached = false
        alternativeText = nil
        showingAlternative = false
        feedback = 0

        do {
            let output = try await translator.translate(text: trimmed, source: source, target: target)
            guard !output.text.isEmpty else {
                state = .emptyTranslation
                errorMessage = TranslationError.emptyTranslation.errorDescription
                return
            }
            resultText = output.text
            transliteration = output.transliteration ?? ""
            detectedLanguage = output.detectedSource
            resultLanguage = target
            provider = output.provider
            state = .translated
            lastTranslatedAt = Date()
            translationCount += 1

            let record = TranslationRecord(
                sourceText: trimmed,
                targetText: output.text,
                sourceLanguageCode: output.detectedSource.code,
                targetLanguageCode: target.code,
                sourceLanguageName: output.detectedSource.name,
                targetLanguageName: target.name,
                transliteration: output.transliteration,
                source: .text,
                provider: output.provider
            )
            let saved = store.add(record)
            currentRecordID = saved.id
            isFavorite = false
            alternativeText = AlternativeTranslator.alternative(for: trimmed, target: target)
            settings.markTranslationCompleted()

            contextSnapshot = (trimmed, output, output.detectedSource, target)
            await loadContextIfNeeded()
        } catch let error as TranslationError {
            handleTranslationError(error)
        } catch {
            state = .failed
            errorMessage = "翻译失败，请稍后重试。"
        }
    }

    private func handleTranslationError(_ error: TranslationError) {
        switch error {
        case .sameLanguage:
            state = .sourceAndTargetLanguagesAreEqual
        case .emptyTranslation:
            state = .emptyTranslation
        case .languageNotDetected:
            state = .failed
        case .timeout:
            state = .timeout
        default:
            state = .failed
        }
        errorMessage = error.errorDescription
    }

    private func loadContextIfNeeded() async {
        guard settings.isAiContextualizationEnabled, let snapshot = contextSnapshot else { return }
        guard usage.consume(.aiContext) else {
            contextLimitReached = true
            return
        }
        isContextLoading = true
        defer { isContextLoading = false }
        let items = await contextService.makeContext(
            sourceText: snapshot.sourceText,
            output: snapshot.output,
            sourceLanguage: snapshot.source,
            targetLanguage: snapshot.target
        )
        contextItems = items
        if let id = currentRecordID, var record = store.record(id: id) {
            record.contextItems = items
            store.update(record)
        }
    }

    func retryContext() async {
        guard !isContextLoading else { return }
        guard usage.consume(.aiContext) else {
            contextLimitReached = true
            return
        }
        contextLimitReached = false
        await loadContextIfNeededWithoutConsume()
    }

    private func loadContextIfNeededWithoutConsume() async {
        guard let snapshot = contextSnapshot else { return }
        isContextLoading = true
        defer { isContextLoading = false }
        let items = await contextService.makeContext(
            sourceText: snapshot.sourceText,
            output: snapshot.output,
            sourceLanguage: snapshot.source,
            targetLanguage: snapshot.target
        )
        contextItems = items
    }

    func regenerate() async {
        guard !state.isBusy, !resultText.isEmpty else { return }
        let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let alternative = AlternativeTranslator.alternative(for: trimmed, target: targetLanguage) else {
            ToastCenter.shared.show("暂时没有其他备选表达", icon: "text.bubble", color: .orange)
            return
        }
        state = .regeneratingTranslation
        try? await Task.sleep(nanoseconds: 450_000_000)
        resultText = alternative
        state = .regeneratedTranslation
        if let id = currentRecordID, var record = store.record(id: id) {
            record.targetText = alternative
            record.dateUpdate = Date()
            store.update(record)
        }
        ToastCenter.shared.show("已重新生成译文")
    }

    func showAlternative() {
        guard alternativeText != nil else {
            ToastCenter.shared.show("暂时没有其他备选表达", icon: "text.bubble", color: .orange)
            return
        }
        showingAlternative = true
    }

    func applyAlternative() {
        guard let alternative = alternativeText else { return }
        resultText = alternative
        state = .translationOverride
        showingAlternative = false
        if let id = currentRecordID, var record = store.record(id: id) {
            record.targetText = alternative
            record.dateUpdate = Date()
            store.update(record)
        }
        ToastCenter.shared.show("已切换到备选译法")
    }

    func swapLanguages() {
        settings.swapLanguages()
        if !resultText.isEmpty {
            let previousSource = sourceText
            sourceText = resultText
            resultText = previousSource
            if let id = currentRecordID, var record = store.record(id: id) {
                let oldSourceText = record.sourceText
                record.sourceText = record.targetText
                record.targetText = oldSourceText
                let oldSourceCode = record.sourceLanguageCode
                record.sourceLanguageCode = record.targetLanguageCode
                record.targetLanguageCode = oldSourceCode
                let oldSourceName = record.sourceLanguageName
                record.sourceLanguageName = record.targetLanguageName
                record.targetLanguageName = oldSourceName
                record.dateUpdate = Date()
                store.update(record)
            }
            detectedLanguage = resultLanguage
            resultLanguage = nil
            state = .writing
            contextItems = []
        }
        ToastCenter.shared.show("已交换语言", icon: "arrow.left.arrow.right", color: .blue)
    }

    func pasteFromClipboard() {
        guard let string = UIPasteboard.general.string, !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            ToastCenter.shared.show("剪贴板里没有文字", icon: "doc.on.clipboard", color: .orange)
            return
        }
        sourceText = string
        ToastCenter.shared.show("已粘贴剪贴板内容")
    }

    func clear() {
        sourceText = ""
        resultText = ""
        transliteration = ""
        contextItems = []
        alternativeText = nil
        showingAlternative = false
        currentRecordID = nil
        isFavorite = false
        state = .empty
        errorMessage = nil
        provider = ""
        detectedLanguage = nil
        resultLanguage = nil
        contextLimitReached = false
        feedback = 0
    }

    func fill(_ text: String) {
        sourceText = text
    }

    func speakResult() {
        guard !resultText.isEmpty else { return }
        let target = resultLanguage ?? targetLanguage
        guard !target.isAuto else { return }
        state = .speaking
        SpeechSynthService.shared.speak(resultText, language: target, speed: settings.speechSpeed) { [weak self] in
            guard let self else { return }
            if self.state == .speaking { self.state = .translated }
        }
    }

    func stopSpeaking() {
        SpeechSynthService.shared.stop()
        if state == .speaking { state = .translated }
    }

    func toggleFavorite() {
        guard let id = currentRecordID else {
            ToastCenter.shared.show("翻译完成后才能收藏", icon: "star", color: .orange)
            return
        }
        store.toggleFavorite(id)
        isFavorite.toggle()
        ToastCenter.shared.show(isFavorite ? "已加入收藏" : "已取消收藏", icon: isFavorite ? "star.fill" : "star")
    }

    func setFeedback(_ value: Int) {
        feedback = feedback == value ? 0 : value
        ToastCenter.shared.show(feedback == 0 ? "已取消反馈" : "感谢你的反馈", icon: "hand.thumbsup.fill", color: .blue)
    }

    func recordForCurrentResult() -> TranslationRecord? {
        guard let id = currentRecordID else { return nil }
        return store.record(id: id)
    }

    func handleVoiceTranscript(_ text: String) {
        guard !text.isEmpty else { return }
        sourceText = text
        Task { await translate() }
    }
}

// MARK: - 备选译法

enum AlternativeTranslator {
    private struct Entry {
        let source: String
        let target: [String: String]
    }

    private static let entries: [Entry] = [
        Entry(source: "hello, how are you?", target: ["zh": "嗨，最近怎么样？", "es": "Hola, ¿cómo te va?", "fr": "Salut, comment ça va ?", "ja": "やあ、調子はどう？"]),
        Entry(source: "thank you for your help.", target: ["zh": "多谢你的帮忙。", "es": "Muchas gracias por tu ayuda.", "fr": "Merci beaucoup pour votre aide.", "ja": "手伝ってくれてありがとう。"]),
        Entry(source: "where is the nearest subway station?", target: ["zh": "请问最近的地铁站怎么走？", "es": "¿Me puede indicar dónde está la estación de metro más cercana?", "fr": "Pourriez-vous m'indiquer la station de métro la plus proche ?", "ja": "一番近い地下鉄の駅はどこですか。"]),
        Entry(source: "good morning", target: ["zh": "早上好呀！", "es": "¡Muy buenos días!", "fr": "Bonjour à vous !", "ja": "おはよう！"]),
        Entry(source: "goodbye", target: ["zh": "回头见！", "es": "¡Hasta pronto!", "fr": "À bientôt !", "ja": "またね！"]),
        Entry(source: "i would like a cup of coffee", target: ["zh": "请给我来一杯咖啡。", "es": "Quiero un café, por favor.", "fr": "Je voudrais un café, s'il vous plaît.", "ja": "コーヒーをください。"]),
        Entry(source: "how much does this cost?", target: ["zh": "请问这个卖多少钱？", "es": "¿Cuánto cuesta, por favor?", "fr": "Quel est le prix, s'il vous plaît ?", "ja": "これはいくらですか。"]),
        Entry(source: "你好", target: ["en": "Hi there!", "zh": "嗨，你好呀！"]),
        Entry(source: "谢谢", target: ["en": "Thanks a lot!", "zh": "太感谢了！"]),
        Entry(source: "再见", target: ["en": "See you soon!", "zh": "回头见！"])
    ]

    static func alternative(for sourceText: String, target: AppLanguage) -> String? {
        let normalized = LocalTranslationService.lookupNormalize(sourceText)
        guard let entry = entries.first(where: { LocalTranslationService.lookupNormalize($0.source) == normalized }) else {
            return nil
        }
        return entry.target[target.code] ?? entry.target[target.code == "zh-Hant" ? "zh" : "en"]
    }
}
