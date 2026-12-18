// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import AVFoundation

struct WatchLanguageLTR: Identifiable, Hashable {
    let codeLTR: String
    let nameLTR: String
    var id: String { codeLTR }
}

enum WatchLanguageCatalogLTR {
    static let allLTR: [WatchLanguageLTR] = [
        WatchLanguageLTR(codeLTR: "en", nameLTR: "英语"),
        WatchLanguageLTR(codeLTR: "zh", nameLTR: "中文"),
        WatchLanguageLTR(codeLTR: "es", nameLTR: "西班牙语"),
        WatchLanguageLTR(codeLTR: "fr", nameLTR: "法语"),
        WatchLanguageLTR(codeLTR: "de", nameLTR: "德语"),
        WatchLanguageLTR(codeLTR: "ja", nameLTR: "日语"),
        WatchLanguageLTR(codeLTR: "ko", nameLTR: "韩语"),
        WatchLanguageLTR(codeLTR: "ru", nameLTR: "俄语")
    ]

    static func nameLTR(_ codeLTR: String) -> String {
        allLTR.first { $0.codeLTR == codeLTR }?.nameLTR ?? codeLTR
    }
}

enum WatchTranslationStateLTR {
    case waitingLTR
    case listeningLTR
    case translatingLTR
    case translatedLTR
    case errorLTR

    var titleLTR: String {
        switch self {
        case .waitingLTR: return "点按输入，使用系统听写"
        case .listeningLTR: return "等待语音输入…"
        case .translatingLTR: return "正在翻译…"
        case .translatedLTR: return "翻译完成"
        case .errorLTR: return "翻译失败"
        }
    }
}

struct WatchTranslateLTRView: View {
    @State private var targetCodeLTR = "en"
    @State private var sourceCodeLTR = Locale.current.language.languageCode?.identifier ?? "zh"
    @State private var inputTextLTR = ""
    @State private var translationLTR = ""
    @State private var stateLTR: WatchTranslationStateLTR = .waitingLTR
    @State private var errorMessageLTR: String?
    @FocusState private var inputFocusedLTR: Bool

    private var sourceNameLTR: String {
        WatchLanguageCatalogLTR.nameLTR(sourceCodeLTR.hasPrefix("zh") ? "zh" : sourceCodeLTR)
    }

    var body: some View {
        TabView {
            translatePageLTR
                .tabItem { Label("翻译", systemImage: "character.bubble") }
            languagePageLTR
                .tabItem { Label("语言", systemImage: "globe") }
        }
    }

    private var translatePageLTR: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text(sourceNameLTR).font(.caption2)
                    Image(systemName: "arrow.right").font(.system(size: 8, weight: .bold))
                    Text(WatchLanguageCatalogLTR.nameLTR(targetCodeLTR)).font(.caption2.bold())
                }
                .foregroundStyle(.secondary)

                TextField("点按说话或输入", text: $inputTextLTR)
                    .focused($inputFocusedLTR)
                    .submitLabel(.done)
                    .onSubmit { finishInputLTR() }
                    .multilineTextAlignment(.center)

                Button {
                    inputFocusedLTR = true
                } label: {
                    ZStack {
                        Circle().fill(.blue.opacity(0.18)).frame(width: 92, height: 92)
                        Circle().fill(.blue).frame(width: 68, height: 68)
                        Image(systemName: "mic.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .buttonStyle(.plain)
                .disabled(stateLTR == .translatingLTR)

                Text(stateLTR.titleLTR)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                if stateLTR != .waitingLTR {
                    Button("翻译") { finishInputLTR() }
                        .font(.caption2.bold())
                        .disabled(inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || stateLTR == .translatingLTR)
                }
                if !translationLTR.isEmpty {
                    Text(translationLTR)
                        .font(.body.weight(.medium))
                        .multilineTextAlignment(.center)
                    Button {
                        WatchSpeechOutputLTR.shared.speakLTR(translationLTR, languageCodeLTR: targetCodeLTR)
                    } label: {
                        Label("朗读", systemImage: "speaker.wave.2").font(.caption2)
                    }
                    .buttonStyle(.plain)
                }
                if let errorMessageLTR {
                    Text(errorMessageLTR)
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
    }

    private var languagePageLTR: some View {
        List(WatchLanguageCatalogLTR.allLTR) { languageLTR in
            Button {
                targetCodeLTR = languageLTR.codeLTR
            } label: {
                HStack {
                    Text(languageLTR.nameLTR)
                    Spacer()
                    if targetCodeLTR == languageLTR.codeLTR {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .navigationTitle("目标语言")
    }

    private func finishInputLTR() {
        let textLTR = inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textLTR.isEmpty else {
            stateLTR = .errorLTR
            errorMessageLTR = "请先说点什么"
            return
        }
        if let detectedLTR = WatchTextLanguageLTR.detectLTR(textLTR) {
            sourceCodeLTR = detectedLTR
        }
        stateLTR = .translatingLTR
        errorMessageLTR = nil
        Task {
            do {
                let translatedLTR = try await WatchTranslationLTRService().translateLTR(
                    textLTRValue: textLTR,
                    sourceLTRCode: sourceCodeLTR,
                    targetLTRCode: targetCodeLTR
                )
                await MainActor.run {
                    translationLTR = translatedLTR
                    stateLTR = .translatedLTR
                    WatchSpeechOutputLTR.shared.speakLTR(translatedLTR, languageCodeLTR: targetCodeLTR)
                }
            } catch {
                await MainActor.run {
                    stateLTR = .errorLTR
                    errorMessageLTR = (error as? LocalizedError)?.localizedDescription ?? "翻译失败，请重试"
                }
            }
        }
    }
}

enum WatchTextLanguageLTR {
    static func detectLTR(_ textLTR: String) -> String? {
        if textLTR.range(of: "\\p{Han}", options: .regularExpression) != nil { return "zh" }
        if textLTR.range(of: "\\p{Hiragana}|\\p{Katakana}", options: .regularExpression) != nil { return "ja" }
        if textLTR.range(of: "\\p{Hangul}", options: .regularExpression) != nil { return "ko" }
        if textLTR.range(of: "\\p{Cyrillic}", options: .regularExpression) != nil { return "ru" }
        if textLTR.range(of: "\\p{Latin}", options: .regularExpression) != nil { return "en" }
        return nil
    }
}

final class WatchSpeechOutputLTR: @unchecked Sendable {
    static let shared = WatchSpeechOutputLTR()
    private let synthesizerLTR = AVSpeechSynthesizer()

    func speakLTR(_ textLTR: String, languageCodeLTR: String) {
        let utteranceLTR = AVSpeechUtterance(string: textLTR)
        utteranceLTR.voice = AVSpeechSynthesisVoice(language: languageCodeLTR == "zh" ? "zh-CN" : languageCodeLTR)
        synthesizerLTR.speak(utteranceLTR)
    }
}
