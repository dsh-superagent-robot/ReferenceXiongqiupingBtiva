import SwiftUI

struct VoiceInputSheet: View {
    @ObservedObject private var theme = ThemeManager.shared
    let language: AppLanguage
    let onFinish: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var recognizer = SpeechRecognizer()
    @State private var didStart = false
    @State private var pulse = false
    @State private var lastTranscript = ""

    var body: some View {
        VStack(spacing: 18) {
            SheetHandle()
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(recognizer.isRecording ? "正在聆听…" : "语音翻译")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    Text("请用\(language.name)说话，完成后自动翻译")
                        .font(.system(size: 12))
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                StatusBadge(text: language.name, icon: "globe")
            }
            .padding(.horizontal, 20)

            ZStack {
                if recognizer.isRecording {
                    Circle()
                        .stroke(theme.accent.opacity(0.18), lineWidth: 2)
                        .frame(width: 128, height: 128)
                        .scaleEffect(pulse ? 1.18 : 0.92)
                        .opacity(pulse ? 0.2 : 0.7)
                        .animation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true), value: pulse)
                }
                Circle()
                    .fill(theme.brandGradient)
                    .frame(width: 88, height: 88)
                    .shadow(color: theme.accent.opacity(0.35), radius: 20, x: 0, y: 10)
                Image(systemName: recognizer.isRecording ? "waveform" : "mic.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(height: 150)
            .onAppear { pulse = true }

            ScrollView {
                Text(recognizer.transcript.isEmpty ? (recognizer.isRecording ? "请开始说话…" : "点击下方按钮开始识别") : recognizer.transcript)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(recognizer.transcript.isEmpty ? theme.textTertiary : theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 28)
            }
            .frame(maxHeight: 150)

            if let error = recognizer.errorMessage {
                VStack(spacing: 8) {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundColor(theme.danger)
                        .multilineTextAlignment(.center)
                    Button {
                        useDemo()
                    } label: {
                        Text("使用示例语音")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.accent)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
            }

            Spacer(minLength: 4)

            HStack(spacing: 12) {
                Button {
                    recognizer.stop()
                    dismiss()
                } label: {
                    Text("取消")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Capsule().fill(theme.fieldBackground))
                }
                .buttonStyle(PressableButtonStyle())

                PrimaryActionButton(
                    title: recognizer.isRecording ? "完成并翻译" : "开始说话",
                    icon: recognizer.isRecording ? "checkmark" : "mic.fill"
                ) {
                    if recognizer.isRecording {
                        recognizer.stop()
                        let text = recognizer.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
                        if text.isEmpty {
                            ToastCenter.shared.show("没有识别到语音，请再试一次", icon: "mic.slash", color: .orange)
                        } else {
                            onFinish(text)
                            dismiss()
                        }
                    } else {
                        Task { await recognizer.start(language: language) { text, _ in
                            lastTranscript = text
                        } }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
        }
        .background(AppBackground())
        .onAppear {
            guard !didStart else { return }
            didStart = true
            Task {
                try? await Task.sleep(nanoseconds: 300_000_000)
                await recognizer.start(language: language) { text, _ in
                    lastTranscript = text
                }
            }
        }
        .onDisappear {
            recognizer.stop()
        }
    }

    private func useDemo() {
        let demo: String
        switch language.code {
        case "zh", "zh-Hant": demo = "你好，很高兴认识你。"
        case "ja": demo = "こんにちは、お元気ですか？"
        case "ko": demo = "안녕하세요, 만나서 반갑습니다."
        case "fr": demo = "Bonjour, comment allez-vous ?"
        case "de": demo = "Guten Morgen, wie geht es dir?"
        case "es": demo = "Hola, ¿cómo estás?"
        default: demo = "Hello, how are you?"
        }
        onFinish(demo)
        dismiss()
    }
}
