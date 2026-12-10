import SwiftUI
import AVFoundation

struct WatchTranslateView: View {
    @AppStorage("watchTargetLanguage") private var targetCode = "zh"
    @State private var state: WatchTranslateState = .waiting
    @State private var sourceText = ""
    @State private var translatedText = ""
    @State private var sourceLanguage: AppLanguage?
    @State private var errorText: String?
    @FocusState private var inputFocused: Bool

    private var target: AppLanguage { LanguageCatalog.language(for: targetCode) }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text("\(sourceLanguage?.name ?? "自动检测") → \(target.name)")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                content

                HStack(spacing: 6) {
                    TextField("说点什么…", text: $sourceText)
                        .focused($inputFocused)
                        .font(.caption)
                    Button {
                        inputFocused = true
                    } label: {
                        Image(systemName: "mic.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    .buttonStyle(.plain)
                }
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.15)))

                Button {
                    inputFocused = false
                    Task { await translate() }
                } label: {
                    Label("翻译", systemImage: "character.bubble.fill")
                        .font(.caption)
                }
                .buttonStyle(.borderedProminent)
                .disabled(sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.vertical, 6)
        }
        .onAppear { inputFocused = true }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .waiting:
            Text("Listen to any text")
                .font(.headline)
                .multilineTextAlignment(.center)
        case .listening:
            Text("I am listening...")
                .font(.caption)
        case .translating:
            ProgressView()
        case .translated:
            VStack(spacing: 6) {
                Text(translatedText)
                    .font(.system(size: 19, weight: .semibold))
                    .multilineTextAlignment(.center)
                Text(sourceText)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                Button {
                    WatchSpeech.speak(translatedText, language: target)
                } label: {
                    Label("朗读", systemImage: "speaker.wave.2.fill")
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        case .error:
            Text(errorText ?? "出了点问题")
                .font(.caption)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
            Button("重试") { state = .waiting }
                .font(.caption)
        }
    }

    private func translate() async {
        let trimmed = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        state = .translating
        do {
            let output = try await LocalTranslationService.shared.translate(
                text: trimmed,
                source: LanguageCatalog.auto,
                target: target
            )
            translatedText = output.text
            sourceLanguage = output.detectedSource
            state = .translated
            WatchSpeech.speak(output.text, language: target)
        } catch {
            state = .error
            errorText = (error as? LocalizedError)?.errorDescription ?? "Language not supported"
        }
    }
}

enum WatchTranslateState {
    case waiting
    case listening
    case translating
    case translated
    case error
}

enum WatchSpeech {
    private static var synthesizer = AVSpeechSynthesizer()

    static func speak(_ text: String, language: AppLanguage) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language.speechLocale)
        synthesizer.speak(utterance)
    }
}
