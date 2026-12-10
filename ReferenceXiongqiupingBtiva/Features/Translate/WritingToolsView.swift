import SwiftUI
import UIKit

struct WritingToolsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var usage = UsageLimiter.shared
    @EnvironmentObject private var router: AppRouter
    @Environment(\.dismiss) private var dismiss

    let initialText: String
    let onApply: (String) -> Void

    @State private var text: String
    @State private var tone: WritingTone = .keepOriginal
    @State private var length: WritingLength = .keepOriginal
    @State private var fixGrammar = false
    @State private var result: String?
    @State private var previousResult: String?
    @State private var isGenerating = false
    @State private var didCopy = false

    init(initialText: String, onApply: @escaping (String) -> Void) {
        self.initialText = initialText
        self.onApply = onApply
        _text = State(initialValue: initialText)
    }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                SheetHandle()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI 写作")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        Text("调整语气与长度，结果写回输入框")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(theme.textSecondary)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(theme.fieldBackground))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("原文")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.textTertiary)
                            TextEditor(text: $text)
                                .font(.system(size: 16))
                                .foregroundColor(theme.textPrimary)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 100, maxHeight: 150)
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(theme.cardBackground)
                                )
                            HStack {
                                Text("\(wordCount) 个词")
                                    .font(.system(size: 11))
                                    .foregroundColor(wordCount < 2 ? theme.danger : theme.textTertiary)
                                Spacer()
                                Text("至少需要 2 个词")
                                    .font(.system(size: 11))
                                    .foregroundColor(theme.textTertiary)
                            }
                        }

                        optionGroup(title: "语气") {
                            ForEach(WritingTone.allCases) { option in
                                chip(option.displayName, selected: tone == option) {
                                    tone = option
                                }
                            }
                        }

                        optionGroup(title: "长度") {
                            ForEach(WritingLength.allCases) { option in
                                chip(option.displayName, selected: length == option) {
                                    length = option
                                }
                            }
                        }

                        Toggle(isOn: $fixGrammar) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.seal")
                                    .foregroundColor(theme.accent)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("修正拼写与语法")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(theme.textPrimary)
                                    Text("保持原语言，不翻译成英文")
                                        .font(.system(size: 10))
                                        .foregroundColor(theme.textTertiary)
                                }
                            }
                        }
                        .tint(theme.accent)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(theme.cardBackground)
                        )

                        if let result {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("改写结果")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(theme.textTertiary)
                                    Spacer()
                                    Button {
                                        UIPasteboard.general.string = result
                                        didCopy = true
                                        ToastCenter.shared.show("已复制改写结果")
                                    } label: {
                                        Image(systemName: didCopy ? "checkmark" : "doc.on.doc")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(theme.accent)
                                    }
                                    .buttonStyle(.plain)
                                }
                                Text(result)
                                    .font(.system(size: 17))
                                    .foregroundColor(theme.textPrimary)
                                    .lineSpacing(5)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(theme.accent.opacity(0.07))
                                    )
                                AIElementsDisclaimer()
                            }
                        } else if isGenerating {
                            HStack(spacing: 10) {
                                LoadingPulse()
                                Text("正在根据你的选择改写…")
                                    .font(.system(size: 13))
                                    .foregroundColor(theme.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(theme.cardBackground)
                            )
                        }

                        HStack(spacing: 10) {
                            if result != nil {
                                Button {
                                    previousResult = result
                                    result = nil
                                    ToastCenter.shared.show("已撤销，可重新生成", icon: "arrow.uturn.backward")
                                } label: {
                                    Text("撤销")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(theme.textSecondary)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(Capsule().fill(theme.fieldBackground))
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                            Button {
                                Task { await generate() }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "sparkles")
                                    Text(result == nil ? "生成改写" : "重新生成")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.accent)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(Capsule().fill(theme.accent.opacity(0.10)))
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }

                VStack(spacing: 8) {
                    PrimaryActionButton(
                        title: "写回输入框",
                        icon: "arrow.down.to.line",
                        enabled: result != nil
                    ) {
                        if let result {
                            onApply(result)
                            dismiss()
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "info.circle")
                        Text("AI 改写由本地规则生成示例；接入 AI 服务后将使用完整模型。")
                    }
                    .font(.system(size: 9))
                    .foregroundColor(theme.textTertiary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 14)
                .background(.ultraThinMaterial)
            }
        }
    }

    private var wordCount: Int {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        let cjkCount = trimmed.filter { $0.unicodeScalars.first.map { (0x4E00...0x9FFF).contains($0.value) } ?? false }.count
        let latinCount = trimmed.split(whereSeparator: { $0 == " " || $0 == "\n" || $0 == "\t" }).count
        return max(cjkCount, latinCount)
    }

    private func optionGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.textTertiary)
            FlowChips(content: content)
        }
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(selected ? .white : theme.textSecondary)
                .padding(.horizontal, 14)
                .frame(height: 36)
                .background(Capsule().fill(selected ? theme.accent : theme.fieldBackground))
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func generate() async {
        guard wordCount >= 2 else {
            ToastCenter.shared.show("至少输入 2 个词后再试", icon: "exclamationmark.circle.fill", color: .orange)
            return
        }
        guard usage.consume(.writing) else {
            router.presentUsagePaywall(.writing)
            return
        }
        isGenerating = true
        try? await Task.sleep(nanoseconds: 700_000_000)
        let output = WritingEngine.rewrite(text: text, tone: tone, length: length, fixGrammar: fixGrammar)
        previousResult = result
        result = output
        isGenerating = false
    }
}

struct FlowChips<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        // 使用自适应换行布局
        WrappingHStack {
            content
        }
    }
}

struct WrappingHStack<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 8)], alignment: .leading, spacing: 8) {
            content
        }
    }
}

enum WritingTone: String, CaseIterable, Identifiable {
    case keepOriginal
    case friendly
    case professional
    case funny
    case flirty
    case simplified

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .keepOriginal: return "保持原样"
        case .friendly: return "友好"
        case .professional: return "专业"
        case .funny: return "幽默"
        case .flirty: return "俏皮"
        case .simplified: return "简化"
        }
    }
}

enum WritingLength: String, CaseIterable, Identifiable {
    case keepOriginal
    case concise
    case extended

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .keepOriginal: return "保持原长"
        case .concise: return "精简"
        case .extended: return "扩展"
        }
    }
}

enum WritingEngine {
    static func rewrite(text: String, tone: WritingTone, length: WritingLength, fixGrammar: Bool) -> String {
        var output = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let isChinese = containsCJK(output)

        if fixGrammar {
            output = output.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            if !isChinese, let first = output.first {
                output = String(first).uppercased() + output.dropFirst()
            }
            if !output.hasSuffix(".") && !output.hasSuffix("!") && !output.hasSuffix("?")
                && !output.hasSuffix("。") && !output.hasSuffix("！") && !output.hasSuffix("？") {
                output += isChinese ? "。" : "."
            }
        }

        switch tone {
        case .keepOriginal: break
        case .friendly:
            output = isChinese ? "嘿，\(output)" : "Hey, \(lowerFirst(output))"
        case .professional:
            output = isChinese ? "您好，\(output)" : "Hello, \(output)"
        case .funny:
            output = isChinese ? "\(output) 开个玩笑～" : "\(output) Just kidding!"
        case .flirty:
            output = isChinese ? "亲爱的，\(output)" : "Hey you, \(output)"
        case .simplified:
            output = shorten(output)
        }

        switch length {
        case .keepOriginal: break
        case .concise:
            output = shorten(output)
        case .extended:
            output += isChinese ? " 希望这对你有帮助。" : " I hope this helps."
        }

        return output
    }

    private static func shorten(_ text: String) -> String {
        let separators = ["。", "！", "？", ".", "!", "?"]
        var cutIndex = text.endIndex
        for separator in separators {
            if let range = text.range(of: separator), range.upperBound < cutIndex {
                cutIndex = range.upperBound
            }
        }
        let shortened = String(text[..<cutIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
        return shortened.isEmpty ? text : shortened
    }

    private static func containsCJK(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
    }

    private static func lowerFirst(_ text: String) -> String {
        guard let first = text.first else { return text }
        return String(first).lowercased() + String(text.dropFirst())
    }
}
