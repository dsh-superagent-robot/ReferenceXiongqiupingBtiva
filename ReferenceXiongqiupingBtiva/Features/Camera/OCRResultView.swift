import SwiftUI

struct OCRResultView: View {
    let result: OCRTranslationResult

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var router: AppRouter
    @ObservedObject private var store = TranslationStore.shared
    @State private var showOriginal = false
    @State private var isFavorite = false
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x15171C), Color(hex: 0x1D2230)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    SheetHandle()

                    HStack(spacing: 8) {
                        Text(result.targetLanguage.flag)
                        Text(result.targetLanguage.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        StatusBadge(text: "拍照翻译", icon: "camera.fill", color: Color(hex: 0x64D2FF))
                        Spacer()
                        Button {
                            SpeechSynthService.shared.speak(result.translatedText, language: result.targetLanguage)
                        } label: {
                            Image(systemName: SpeechSynthService.shared.isSpeaking ? "stop.fill" : "play.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                        .buttonStyle(.plain)
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(Color.white.opacity(0.10)))
                        }
                        .buttonStyle(.plain)
                    }

                    if !result.translatedText.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(result.translatedText)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                                .lineSpacing(6)
                                .textSelection(.enabled)
                            if let transliteration = result.transliteration, !transliteration.isEmpty {
                                Text(transliteration)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.5))
                                    .lineSpacing(3)
                            }
                            if let error = result.errorText {
                                Text(error)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: 0xFF9F0A))
                            }
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.white.opacity(0.07))
                        )
                    } else if let error = result.errorText {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundColor(Color(hex: 0xFF9F0A))
                                Text("翻译暂不可用")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            Text(error)
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(hex: 0xFF9F0A).opacity(0.10))
                        )
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showOriginal.toggle() }
                    } label: {
                        HStack {
                            Text("识别到的原文 · \(result.detectedLanguage.name)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.55))
                            Spacer()
                            Image(systemName: showOriginal ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                    .buttonStyle(.plain)

                    if showOriginal {
                        Text(result.sourceText)
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.75))
                            .lineSpacing(4)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.white.opacity(0.05))
                            )
                    }

                    HStack(spacing: 10) {
                        resultAction(icon: "doc.on.doc", title: "复制译文") {
                            UIPasteboard.general.string = result.translatedText
                            ToastCenter.shared.show("译文已复制")
                        }
                        resultAction(icon: "star", title: isFavorite ? "已收藏" : "收藏") {
                            guard let id = result.recordID else {
                                ToastCenter.shared.show("这条结果未写入历史", icon: "info.circle", color: .orange)
                                return
                            }
                            store.toggleFavorite(id)
                            isFavorite.toggle()
                        }
                        resultAction(icon: "square.and.arrow.up", title: "分享") {
                            shareItems = [result.translatedText]
                            showShare = true
                        }
                        resultAction(icon: "clock.arrow.circlepath", title: "历史") {
                            dismiss()
                            router.historyInitialTab = 0
                            router.open(.history)
                        }
                    }

                    AIElementsDisclaimer(text: "识别与翻译由设备端能力完成，结果可能存在偏差。")
                        .opacity(0.7)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            if let id = result.recordID {
                isFavorite = store.record(id: id)?.isFavorite ?? false
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
    }

    private func resultAction(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                Text(title)
                    .font(.system(size: 9, weight: .medium))
            }
            .foregroundColor(.white.opacity(0.8))
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.07))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}
