// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import GroupActivities
import UIKit

struct TranslationSharePlayActivityLTR: GroupActivity {
    static let activityIdentifierLTR = "com.translator.camera.clue.sharedtranslation"

    var metadata: GroupActivityMetadata {
        var metadataLTRValue = GroupActivityMetadata()
        metadataLTRValue.title = "实时翻译通话"
        metadataLTRValue.type = .generic
        metadataLTRValue.previewImage = UIImage(systemName: "character.bubble.fill")?.cgImage
        return metadataLTRValue
    }
}

struct FaceTimeMessageLTR: Codable, Identifiable, Sendable {
    let id: UUID
    let messageLTRSender: String
    let messageLTRSourceText: String
    let messageLTRTranslatedText: String
    let messageLTRSourceCode: String
    let messageLTRTargetCode: String
    let messageLTRDate: Date
    let messageLTRType: String
}

struct FaceTimeTranslationLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @StateObject private var recognizerLTR = SpeechLTRRecognizer()
    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    @State private var sessionLTR: GroupSession<TranslationSharePlayActivityLTR>?
    @State private var messengerLTR: GroupSessionMessenger?
    @State private var messagesLTR: [FaceTimeMessageLTR] = []
    @State private var inputTextLTR = ""
    @State private var sourceCodeLTR = UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "zh"
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en"
    @State private var isTranslatingLTR = false
    @State private var isStartingLTR = false
    @State private var errorMessageLTR: String?
    @State private var sessionStateLTR = "等待加入共享会话"
    @State private var observationTaskLTR: Task<Void, Never>?
    @State private var messageTaskLTR: Task<Void, Never>?
    @State private var showLanguagePickerLTR = false

    private var sourceLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedSourceLTR(sourceCodeLTR)
    }

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "通话翻译", subtitleLTR: "SharePlay 共享实时译文")
            ScrollView {
                VStack(spacing: 14) {
                    sessionCardLTR
                    if !messagesLTR.isEmpty {
                        VStack(spacing: 9) {
                            ForEach(messagesLTR) { messageLTR in
                                messageBubbleLTR(messageLTR)
                            }
                        }
                    } else {
                        LTREmptyState(
                            symbolLTR: "person.2.wave.2.fill",
                            titleLTR: "和通话中的朋友一起翻译",
                            messageLTR: "在 FaceTime 通话中发起共享，双方输入的文本会实时翻译并同步。"
                        )
                    }
                    if let errorMessageLTR {
                        LTRInlineError(messageLTR: errorMessageLTR)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
            if sessionLTR != nil {
                inputBarLTR
            }
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showLanguagePickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择译文语言",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
            }
        }
        .task { startSessionObservationLTR() }
        .onDisappear {
            observationTaskLTR?.cancel()
            messageTaskLTR?.cancel()
            recognizerLTR.resetLTR()
            speechLTR.stopLTR()
        }
    }

    private var sessionCardLTR: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "shareplay")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                VStack(alignment: .leading, spacing: 2) {
                    Text(sessionLTR == nil ? "未加入共享会话" : "共享会话已连接")
                        .font(.system(size: 15, weight: .semibold))
                    Text(sessionStateLTR)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            HStack(spacing: 8) {
                Button {
                    startActivityLTR()
                } label: {
                    Text(sessionLTR == nil ? "发起共享" : "已发起")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isStartingLTR || sessionLTR != nil)
                Button {
                    showLanguagePickerLTR = true
                } label: {
                    HStack(spacing: 4) {
                        Text("\(sourceLanguageLTR.langLTRFlag) \(sourceLanguageLTR.langLTRName)")
                        Image(systemName: "arrow.right")
                        Text("\(targetLanguageLTR.langLTRFlag) \(targetLanguageLTR.langLTRName)")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                }
                .buttonStyle(.plain)
                Spacer()
                if sessionLTR != nil {
                    Button("结束") { endSessionLTR() }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(15)
        .ltrGlassCard(cornerLTR: 20)
    }

    private var inputBarLTR: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                TextField("输入要翻译的内容…", text: $inputTextLTR)
                    .font(.system(size: 14))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                Button {
                    sendTextLTR()
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR), in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isTranslatingLTR)
            }
            Button {
                toggleMicLTR()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: recognizerLTR.isRecordingLTR ? "stop.fill" : "mic.fill")
                    Text(recognizerLTR.isRecordingLTR ? "结束录音" : "语音输入")
                    if isTranslatingLTR {
                        ProgressView().tint(.white).scaleEffect(0.65)
                    }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(
                    Capsule().fill(recognizerLTR.isRecordingLTR ? themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                )
            }
            .buttonStyle(.plain)
            .disabled(isTranslatingLTR)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private func messageBubbleLTR(_ messageLTR: FaceTimeMessageLTR) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(messageLTR.messageLTRSender)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                Spacer()
                Text("\(LanguageLTRCatalog.nameLTR(messageLTR.messageLTRSourceCode)) → \(LanguageLTRCatalog.nameLTR(messageLTR.messageLTRTargetCode))")
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
            }
            Text(messageLTR.messageLTRSourceText)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(messageLTR.messageLTRTranslatedText)
                .font(.system(size: 15, weight: .medium))
                .textSelection(.enabled)
                .onTapGesture {
                    speechLTR.speakLTR(textLTRValue: messageLTR.messageLTRTranslatedText, languageCodeLTR: messageLTR.messageLTRTargetCode)
                }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ltrGlassCard(cornerLTR: 15)
    }

    private func startSessionObservationLTR() {
        observationTaskLTR?.cancel()
        observationTaskLTR = Task {
            for await sessionLTRValue in TranslationSharePlayActivityLTR.sessions() {
                await MainActor.run {
                    sessionLTR = sessionLTRValue
                    sessionStateLTR = "共享会话已连接，可以开始翻译"
                    let messengerLTRValue = GroupSessionMessenger(session: sessionLTRValue)
                    messengerLTR = messengerLTRValue
                    observeMessagesLTR(messengerLTRValue)
                }
            }
        }
    }

    private func observeMessagesLTR(_ messengerLTRValue: GroupSessionMessenger) {
        messageTaskLTR?.cancel()
        messageTaskLTR = Task {
            for await (messageLTRValue, _) in messengerLTRValue.messages(of: FaceTimeMessageLTR.self) {
                await MainActor.run {
                    messagesLTR.append(messageLTRValue)
                }
            }
        }
    }

    private func startActivityLTR() {
        guard !isStartingLTR else { return }
        isStartingLTR = true
        errorMessageLTR = nil
        Task {
            do {
                let activityLTR = TranslationSharePlayActivityLTR()
                let activatedLTR = try await activityLTR.activate()
                await MainActor.run {
                    isStartingLTR = false
                    sessionStateLTR = activatedLTR ? "已发起共享，等待朋友加入…" : "共享发起取消"
                }
            } catch {
                await MainActor.run {
                    isStartingLTR = false
                    errorMessageLTR = "无法发起 SharePlay：\(error.localizedDescription)"
                }
            }
        }
    }

    private func endSessionLTR() {
        recognizerLTR.resetLTR()
        sessionLTR?.leave()
        sessionLTR = nil
        messengerLTR = nil
        messagesLTR = []
        sessionStateLTR = "已离开共享会话"
        messageTaskLTR?.cancel()
        messageTaskLTR = nil
    }

    private func sendTextLTR() {
        let textLTR = inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textLTR.isEmpty, !isTranslatingLTR else { return }
        inputTextLTR = ""
        Task { await translateAndSendLTR(textLTR) }
    }

    private func toggleMicLTR() {
        if recognizerLTR.isRecordingLTR {
            recognizerLTR.stopLTR()
            Task {
                try? await Task.sleep(nanoseconds: 800_000_000)
                let textLTR = recognizerLTR.transcriptLTR.trimmingCharacters(in: .whitespacesAndNewlines)
                if !textLTR.isEmpty {
                    await translateAndSendLTR(textLTR)
                }
            }
            return
        }
        Task {
            let startedLTR = await recognizerLTR.startLTR(languageCodeLTR: sourceLanguageLTR.langLTRCode)
            if !startedLTR {
                await MainActor.run {
                    errorMessageLTR = recognizerLTR.permissionMessageLTR ?? recognizerLTR.errorMessageLTR ?? "无法开始录音"
                }
            }
        }
    }

    @MainActor
    private func translateAndSendLTR(_ textLTR: String) async {
        guard !isTranslatingLTR else { return }
        isTranslatingLTR = true
        errorMessageLTR = nil
        do {
            let resultLTR = try await appLTR.translationsFeatureLTR.translateLTR(
                TranslationLTRRequest(
                    requestLTRText: textLTR,
                    requestLTRSourceCode: sourceCodeLTR,
                    requestLTRTargetCode: targetCodeLTR,
                    requestLTRModel: .volcanoLTR,
                    requestLTRPreferOffline: false,
                    requestLTRTextSource: "facetime"
                )
            )
            let messageLTR = FaceTimeMessageLTR(
                id: UUID(),
                messageLTRSender: "我",
                messageLTRSourceText: textLTR,
                messageLTRTranslatedText: resultLTR.resultLTRTranslatedText,
                messageLTRSourceCode: resultLTR.resultLTRDetectedSourceCode.isEmpty ? sourceCodeLTR : resultLTR.resultLTRDetectedSourceCode,
                messageLTRTargetCode: targetCodeLTR,
                messageLTRDate: Date(),
                messageLTRType: "sender"
            )
            messagesLTR.append(messageLTR)
            if let messengerLTR {
                try? await messengerLTR.send(messageLTR)
            }
            speechLTR.speakLTR(textLTRValue: messageLTR.messageLTRTranslatedText, languageCodeLTR: targetCodeLTR)
            isTranslatingLTR = false
        } catch {
            isTranslatingLTR = false
            errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "翻译失败，请重试"
        }
    }
}
