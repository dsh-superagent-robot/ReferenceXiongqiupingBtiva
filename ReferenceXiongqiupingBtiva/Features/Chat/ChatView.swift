import SwiftUI
import UIKit

struct ChatMessage: Identifiable, Equatable {
    enum Role: String {
        case user
        case assistant
        case error
    }

    let id = UUID()
    var role: Role
    var text: String
    var isStreaming: Bool = false
    var feedback: Int = 0
    var followUps: [String] = []
    var retryText: String?
}

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var input: String = ""
    @Published var isStreaming = false
    @Published var quotaExhausted = false
    @Published var showResetAlert = false
    @Published var lastErrorPrompt: String?

    private let settings = SettingsStore.shared
    private let usage = UsageLimiter.shared
    private let network = NetworkMonitor.shared

    let suggestions: [String] = [
        "把「你好，很高兴认识你」翻译成英语",
        "帮我把这句话改得更正式：明天见",
        "机场怎么走？用英语怎么说",
        "介绍一下这句话的语气"
    ]

    func reset() {
        messages.removeAll()
        input = ""
        quotaExhausted = false
        lastErrorPrompt = nil
    }

    func send(_ rawText: String? = nil) {
        let text = (rawText ?? input).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isStreaming else { return }
        if rawText == nil { input = "" }

        messages.append(ChatMessage(role: .user, text: text))

        guard network.isConnected else {
            messages.append(ChatMessage(
                role: .error,
                text: "我暂时无法连接网络，请检查网络连接后再试。",
                retryText: text
            ))
            lastErrorPrompt = text
            return
        }

        guard usage.consume(.chat) else {
            quotaExhausted = true
            messages.append(ChatMessage(
                role: .error,
                text: "今日 AI 对话额度已用完。升级会员后可不限次数使用，额度每天 0 点重置。",
                followUps: []
            ))
            return
        }

        isStreaming = true
        let reply = makeReply(for: text)
        let followUps = makeFollowUps(for: text)
        var message = ChatMessage(role: .assistant, text: "", isStreaming: true)
        let messageID = message.id
        messages.append(message)

        Task {
            if ProcessInfo.processInfo.arguments.contains("-uiTestFast") {
                try? await Task.sleep(nanoseconds: 60_000_000)
                message.isStreaming = false
                message.text = reply
                message.followUps = followUps
                if let messageIndex = messages.firstIndex(where: { $0.id == messageID }) {
                    messages[messageIndex] = message
                }
                isStreaming = false
                return
            }
            try? await Task.sleep(nanoseconds: 280_000_000)
            let characters = Array(reply)
            var buffer = ""
            for (index, character) in characters.enumerated() {
                buffer.append(character)
                if index % 2 == 0 || index == characters.count - 1 {
                    if let messageIndex = messages.firstIndex(where: { $0.id == messageID }) {
                        message.text = buffer
                        messages[messageIndex] = message
                    }
                    try? await Task.sleep(nanoseconds: 16_000_000)
                }
            }
            message.isStreaming = false
            message.text = reply
            message.followUps = followUps
            if let messageIndex = messages.firstIndex(where: { $0.id == messageID }) {
                messages[messageIndex] = message
            }
            isStreaming = false
        }
    }

    func retry(_ prompt: String) {
        messages.removeAll { $0.role == .error && $0.retryText == prompt }
        send(prompt)
    }

    func setFeedback(_ value: Int, messageID: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == messageID }) else { return }
        messages[index].feedback = messages[index].feedback == value ? 0 : value
    }

    // MARK: - 本地回复

    private func makeReply(for text: String) -> String {
        let lower = text.lowercased()

        if text.contains("翻译") || lower.contains("translate") {
            let extracted = extractTranslationTarget(text)
            let target = extracted.language ?? settings.targetLanguage
            let source = extracted.text
            if let translated = LocalTranslationService.shared.fastTranslate(
                text: source,
                source: LanguageCatalog.auto,
                target: target
            ) {
                return """
                可以，这里是\(target.name)译文：

                \(translated)

                原文：\(source)
                使用「本地词典」引擎生成。若需要更自然的表达，可以告诉我使用场景，我会帮你调整语气。
                """
            }
            return "我试着翻译了，但这段内容暂时不在本地词典覆盖范围内。可以换一种更常见的说法，或在翻译页选择更多语言。"
        }

        if text.contains("正式") || text.contains("改写") || text.contains("语气") || lower.contains("professional") {
            let content = text
                .replacingOccurrences(of: "帮我把这句话改得更正式：", with: "")
                .replacingOccurrences(of: "帮我把这句话改得更正式", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let rewritten = WritingEngine.rewrite(text: content.isEmpty ? text : content, tone: .professional, length: .keepOriginal, fixGrammar: true)
            return """
            更正式的表达可以这样写：

            \(rewritten)

            我保留了原意，去掉了口语化的开头，并补全了句子结构。
            """
        }

        if text.contains("怎么走") || text.contains("机场") || text.contains("车站") {
            let target = settings.targetLanguage
            let phrase = "How do I get to the airport?"
            let translated = LocalTranslationService.shared.fastTranslate(text: phrase, source: LanguageCatalog.language(for: "en"), target: target) ?? phrase
            return """
            如果你在问路，可以这样说：

            英语：How do I get to the airport?
            \(target.name)：\(translated)

            把 airport 换成车站、酒店或地铁站，也能直接使用。
            """
        }

        if text.contains("你好") || text.contains("hi") || text.contains("hello") {
            return """
            你好！我可以帮你做这些事：

            · 翻译一句话，并解释语气和用法
            · 把表达改得更正式或更口语
            · 给出旅行中常用的说法

            直接把你想翻译或想问的内容发给我就行。
            """
        }

        if text.contains("语气") {
            return """
            语气通常可以从三个维度判断：正式程度、情绪强度和距离感。

            例如「你好」偏中性，「您好」更正式，「嗨」更随意。如果你告诉我使用场景（邮件、当面、客服），我可以帮你选更合适的表达。
            """
        }

        return """
        我明白了。当前运行在本地智能模式，我可以帮你翻译常用表达、调整语气，或给出旅行场景的说法。

        你可以试试：「把这句话翻译成英语」「帮我改得更正式」「机场怎么走？」。需要更完整的 AI 能力时，可以在会员中心了解高级能力。
        """
    }

    private func makeFollowUps(for text: String) -> [String] {
        if text.contains("翻译") {
            return ["换一种更口语的说法", "这句话适合正式场合吗？", "再翻译成日语"]
        }
        if text.contains("正式") {
            return ["再简短一点", "换成更友好的语气", "给我一个英文版本"]
        }
        return ["再举一个例子", "这句话怎么翻译？", "帮我写得更正式"]
    }

    private func extractTranslationTarget(_ text: String) -> (text: String, language: AppLanguage?) {
        var content = text
        if let colon = text.firstIndex(of: "：") {
            content = String(text[text.index(after: colon)...])
        } else if let colon = text.firstIndex(of: ":") {
            content = String(text[text.index(after: colon)...])
        }
        content = content
            .replacingOccurrences(of: "把这句话翻译成", with: "")
            .replacingOccurrences(of: "翻译成", with: "")
            .replacingOccurrences(of: "翻译", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let languageMap: [(String, String)] = [
            ("英语", "en"), ("英文", "en"), ("中文", "zh"), ("汉语", "zh"),
            ("日语", "ja"), ("日文", "ja"), ("韩语", "ko"), ("法语", "fr"),
            ("德语", "de"), ("西班牙语", "es"), ("俄语", "ru"), ("泰语", "th")
        ]
        var target: AppLanguage?
        for (name, code) in languageMap where text.contains(name) {
            target = LanguageCatalog.language(for: code)
            content = content.replacingOccurrences(of: name, with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        content = content.trimmingCharacters(in: CharacterSet(charactersIn: "：: ，,。"))
        if content.isEmpty { content = text }
        return (content, target)
    }
}

struct ChatView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var usage = UsageLimiter.shared
    @ObservedObject private var settings = SettingsStore.shared
    @EnvironmentObject private var router: AppRouter
    @StateObject private var model = ChatViewModel()

    @FocusState private var inputFocused: Bool
    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var expandedMessageID: UUID?

    var body: some View {
        VStack(spacing: 0) {
            header
            messagesView
            inputArea
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
        .alert("重置对话？", isPresented: $model.showResetAlert) {
            Button("重置", role: .destructive) { model.reset() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("当前对话和输入内容会被清空。")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            CircleIconButton(icon: "line.3.horizontal", size: 42) {
                router.isMenuOpen = true
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("AI 助手")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    Text("本地")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(theme.color(.airActionPurple))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(theme.color(.airActionPurple).opacity(0.12)))
                }
                Text("今日剩余 \(usage.remaining(.chat)) 次对话")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
            Button {
                model.showResetAlert = true
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(theme.fieldBackground))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var messagesView: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 14) {
                    if model.messages.isEmpty {
                        emptyState
                    }
                    ForEach(model.messages) { message in
                        messageRow(message)
                            .id(message.id)
                    }
                    if model.isStreaming {
                        Color.clear.frame(height: 4)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 16)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: model.messages.count) { _ in
                if let last = model.messages.last {
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(theme.color(.airActionPurple).opacity(0.10))
                    .frame(width: 92, height: 92)
                Text("🦊")
                    .font(.system(size: 44))
            }
            VStack(spacing: 5) {
                Text("有什么可以帮你？")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                Text("用自然语言提问，或试试下面的建议")
                    .font(.system(size: 12))
                    .foregroundColor(theme.textSecondary)
            }
            VStack(spacing: 8) {
                ForEach(model.suggestions, id: \.self) { suggestion in
                    Button {
                        model.send(suggestion)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(theme.color(.airActionPurple))
                            Text(suggestion)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(theme.textPrimary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(theme.textTertiary)
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(theme.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
                        )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.top, 4)
        }
        .padding(.top, 20)
        .padding(.bottom, 30)
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 7) {
            HStack(alignment: .top, spacing: 9) {
                if message.role == .assistant {
                    assistantAvatar
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(message.text.isEmpty ? "…" : message.text)
                        .font(.system(size: 15))
                        .foregroundColor(message.role == .user ? .white : theme.textPrimary)
                        .lineSpacing(4)
                        .textSelection(.enabled)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(message.role == .user
                                      ? theme.accent
                                      : (message.role == .error ? theme.danger.opacity(0.10) : theme.cardBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(message.role == .assistant ? theme.separator.opacity(0.35) : Color.clear, lineWidth: 0.7)
                        )
                    if message.role == .error, let prompt = message.retryText {
                        Button {
                            model.retry(prompt)
                        } label: {
                            Label("重试", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 6)
                        .padding(.leading, 4)
                    }
                }
                if message.role == .user { userAvatar }
            }
            .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)

            if message.role == .assistant, !message.isStreaming {
                actionRow(message)
                if !message.followUps.isEmpty {
                    followUpRow(message.followUps)
                }
            }

            if message.role == .error, model.quotaExhausted {
                Button {
                    router.presentUsagePaywall(.chat)
                } label: {
                    Text("升级会员，继续对话")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(Capsule().fill(theme.accent))
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var assistantAvatar: some View {
        Text("🦊")
            .font(.system(size: 18))
            .frame(width: 34, height: 34)
            .background(Circle().fill(theme.color(.airActionPurple).opacity(0.12)))
    }

    private var userAvatar: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(theme.textSecondary)
            .frame(width: 30, height: 30)
            .background(Circle().fill(theme.fieldBackground))
    }

    private func actionRow(_ message: ChatMessage) -> some View {
        HStack(spacing: 14) {
            actionIcon("doc.on.doc") {
                UIPasteboard.general.string = message.text
                ToastCenter.shared.show("已复制")
            }
            actionIcon("square.and.arrow.up") {
                shareItems = [message.text]
                showShare = true
            }
            actionIcon(message.feedback == 1 ? "hand.thumbsup.fill" : "hand.thumbsup") {
                model.setFeedback(1, messageID: message.id)
            }
            actionIcon(message.feedback == -1 ? "hand.thumbsdown.fill" : "hand.thumbsdown") {
                model.setFeedback(-1, messageID: message.id)
            }
            actionIcon("speaker.wave.2") {
                SpeechSynthService.shared.speak(message.text, language: settings.targetLanguage)
            }
            Spacer()
        }
        .padding(.leading, 43)
    }

    private func actionIcon(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(theme.textTertiary)
        }
        .buttonStyle(.plain)
    }

    private func followUpRow(_ followUps: [String]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(followUps, id: \.self) { followUp in
                    Button {
                        model.send(followUp)
                    } label: {
                        Text(followUp)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(theme.color(.airActionPurple))
                            .padding(.horizontal, 12)
                            .frame(height: 32)
                            .background(Capsule().fill(theme.color(.airActionPurple).opacity(0.08)))
                            .overlay(Capsule().stroke(theme.color(.airActionPurple).opacity(0.16), lineWidth: 0.7))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.leading, 43)
        }
    }

    private var inputArea: some View {
        VStack(spacing: 8) {
            if model.messages.isEmpty, settings.shouldShowSuggestions {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(model.suggestions.prefix(3), id: \.self) { suggestion in
                            Button {
                                model.send(suggestion)
                            } label: {
                                Text(suggestion)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(theme.textSecondary)
                                    .padding(.horizontal, 12)
                                    .frame(height: 32)
                                    .background(Capsule().fill(theme.fieldBackground))
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }

            HStack(alignment: .bottom, spacing: 10) {
                HStack(alignment: .bottom, spacing: 8) {
                    TextField("问点什么，或粘贴一段文字…", text: $model.input, axis: .vertical)
                        .accessibilityIdentifier("chatInput")
                        .font(.system(size: 15))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(1...5)
                        .focused($inputFocused)
                        .disabled(model.isStreaming)
                    if !model.input.isEmpty {
                        Button {
                            model.input = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.textTertiary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(theme.separator.opacity(0.45), lineWidth: 0.7)
                )

                Button {
                    model.send()
                    inputFocused = false
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 46, height: 46)
                        .background(
                            Circle().fill(model.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || model.isStreaming
                                          ? theme.textTertiary.opacity(0.4)
                                          : theme.accent)
                        )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(model.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || model.isStreaming)
                .accessibilityIdentifier("chatSend")
            }
            .padding(.horizontal, 18)

            HStack(spacing: 4) {
                Image(systemName: "info.circle")
                Text("本地智能生成内容可能不准确，请核对结果。")
            }
            .font(.system(size: 9))
            .foregroundColor(theme.textTertiary)
            .padding(.bottom, 6)
        }
        .padding(.top, 8)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) { DividerLine().opacity(0.5) }
    }
}
