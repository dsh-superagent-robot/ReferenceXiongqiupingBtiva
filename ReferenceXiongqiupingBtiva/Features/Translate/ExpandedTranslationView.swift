import SwiftUI

struct ExpandedTranslationView: View {
    let sourceText: String
    let translatedText: String
    let sourceLanguage: AppLanguage
    let targetLanguage: AppLanguage
    let transliteration: String?
    let recordID: String?

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = TranslationStore.shared
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x0B1220), Color(hex: 0x142647)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: 0x007AFF).opacity(0.25))
                .frame(width: 320, height: 320)
                .blur(radius: 100)
                .offset(x: 160, y: -260)

            VStack(spacing: 0) {
                HStack {
                    Text("译文")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Circle().fill(Color.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("原文 · \(sourceLanguage.name)")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white.opacity(0.45))
                            Text(sourceText)
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.7))
                                .lineSpacing(5)
                                .textSelection(.enabled)
                        }

                        Rectangle()
                            .fill(Color.white.opacity(0.12))
                            .frame(height: 0.8)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("\(targetLanguage.flag) \(targetLanguage.name)")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: 0x64D2FF))
                                Spacer()
                                Button {
                                    SpeechSynthService.shared.speak(translatedText, language: targetLanguage)
                                } label: {
                                    Image(systemName: SpeechSynthService.shared.isSpeaking ? "stop.fill" : "play.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(width: 34, height: 34)
                                        .background(Circle().fill(Color.white.opacity(0.14)))
                                }
                                .buttonStyle(.plain)
                            }
                            Text(translatedText)
                                .font(.system(size: 28, weight: .medium))
                                .foregroundColor(.white)
                                .lineSpacing(7)
                                .textSelection(.enabled)
                            if let transliteration, !transliteration.isEmpty {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "textformat.abc")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color(hex: 0xBF5AF2))
                                    Text(transliteration)
                                        .font(.system(size: 15))
                                        .foregroundColor(.white.opacity(0.62))
                                        .lineSpacing(3)
                                }
                            }
                        }

                        HStack(spacing: 10) {
                            action(icon: "doc.on.doc", title: "复制") {
                                UIPasteboard.general.string = translatedText
                                ToastCenter.shared.show("译文已复制")
                            }
                            action(icon: "square.and.arrow.up", title: "分享") {
                                shareItems = [translatedText]
                                showShare = true
                            }
                            action(icon: "doc.richtext", title: "导出 PDF") {
                                exportPDF()
                            }
                            action(icon: "star", title: "收藏") {
                                guard let recordID else { return }
                                store.toggleFavorite(recordID)
                                ToastCenter.shared.show("已更新收藏")
                            }
                        }
                        .padding(.top, 6)

                        AIElementsDisclaimer(text: "AI 生成内容可能不准确，请核对结果。")
                            .opacity(0.7)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
    }

    private func action(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(.white.opacity(0.85))
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func exportPDF() {
        let record: TranslationRecord
        if let recordID, let stored = store.record(id: recordID) {
            record = stored
        } else {
            record = TranslationRecord(
                sourceText: sourceText,
                targetText: translatedText,
                sourceLanguageCode: sourceLanguage.code,
                targetLanguageCode: targetLanguage.code,
                sourceLanguageName: sourceLanguage.name,
                targetLanguageName: targetLanguage.name,
                transliteration: transliteration
            )
        }
        do {
            let url = try PDFExporter.export(records: [record], title: "译文 · \(targetLanguage.name)")
            shareItems = [url]
            showShare = true
        } catch {
            ToastCenter.shared.show(error.localizedDescription, icon: "exclamationmark.circle", color: .orange)
        }
    }
}
