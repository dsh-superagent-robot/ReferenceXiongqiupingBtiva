// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import AVFoundation
import UIKit

enum ConversationModeLTR: String {
    case handsfreeLTR = "handsfree"
    case defaultModeLTR = "defaultMode"

    var modeLTRTitle: String {
        switch self {
        case .handsfreeLTR: return "自动对话"
        case .defaultModeLTR: return "手动对话"
        }
    }

    var modeLTRDescription: String {
        switch self {
        case .handsfreeLTR: return "无需按住设备，说话后自动切换双方语言。"
        case .defaultModeLTR: return "用简单的手动操作掌控对话节奏。"
        }
    }
}

struct ConversationTurnLTR: Identifiable {
    let id = UUID()
    let sourceTextLTR: String
    let translatedTextLTR: String
    let sourceCodeLTR: String
    let targetCodeLTR: String
    let wasSourceSpokenLTR: Bool
}

@MainActor
final class AudioVolumeMonitorLTR: NSObject, ObservableObject {
    @Published private(set) var volumeLTR: Float = 1.0
    private var observationLTR: NSKeyValueObservation?

    override init() {
        super.init()
        volumeLTR = AVAudioSession.sharedInstance().outputVolume
        observationLTR = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] sessionLTR, _ in
            let volumeLTRValue = sessionLTR.outputVolume
            Task { @MainActor in
                self?.volumeLTR = volumeLTRValue
            }
        }
    }
}

struct ConversationLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @StateObject private var recognizerLTR = SpeechLTRRecognizer()
    @StateObject private var volumeMonitorLTR = AudioVolumeMonitorLTR()
    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    @State private var sourceCodeLTR = UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "zh"
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en"
    @State private var modeLTR: ConversationModeLTR = .handsfreeLTR
    @State private var showModeSheetLTR = false
    @State private var showSourcePickerLTR = false
    @State private var showTargetPickerLTR = false
    @State private var activeSideLTR: Bool = true
    @State private var turnsLTR: [ConversationTurnLTR] = []
    @State private var isTranslatingLTR = false
    @State private var errorMessageLTR: String?
    @State private var generationLTR = 0
    @State private var showFeedbackLTR = false
    @State private var conversationEndedCountLTR = 0
    @AppStorage("AirVoiceTrasnlation.voiceSelectedMode") private var storedModeLTR = ""
    @AppStorage("AirVoiceTrasnlation.feedbackAppeared") private var feedbackAppearedLTR = false
    @AppStorage("ltrHandsfreePercent") private var handsfreePercentLTR = 100

    private var sourceLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedSourceLTR(sourceCodeLTR)
    }

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    private var activeLanguageLTR: LanguageLTR {
        activeSideLTR ? sourceLanguageLTR : targetLanguageLTR
    }

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            ScrollViewReader { proxyLTR in
                ScrollView {
                    VStack(spacing: 12) {
                        languageBarLTR
                        if turnsLTR.isEmpty {
                            emptyStateLTR
                        }
                        ForEach(turnsLTR) { turnLTR in
                            turnRowLTR(turnLTR)
                                .id(turnLTR.id)
                        }
                        if isTranslatingLTR {
                            HStack {
                                ProgressView().scaleEffect(0.7)
                                Text("正在翻译…").font(.system(size: 11)).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                        if let errorMessageLTR {
                            LTRInlineError(messageLTR: errorMessageLTR)
                        }
                        Color.clear.frame(height: 8).id("conversationBottomLTR")
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                }
                .scrollIndicators(.hidden)
                .onChange(of: turnsLTR.count) { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxyLTR.scrollTo("conversationBottomLTR", anchor: .bottom)
                    }
                }
            }
            bottomControlsLTR
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showModeSheetLTR) {
            ConversationModeLTRSheet(selectedModeLTR: $modeLTR, onCloseLTR: {
                storedModeLTR = modeLTR.rawValue
                showModeSheetLTR = false
            })
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showSourcePickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择对话语言 A",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: sourceCodeLTR
            ) { languageLTR in
                sourceCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
            }
        }
        .sheet(isPresented: $showTargetPickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择对话语言 B",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
            }
        }
        .alert("这次对话体验如何？", isPresented: $showFeedbackLTR) {
            Button("很喜欢", role: .none) {
                feedbackAppearedLTR = true
            }
            Button("一般", role: .none) {
                feedbackAppearedLTR = true
            }
            Button("稍后", role: .cancel) {}
        } message: {
            Text("花一点时间评价这次对话，帮助我们做得更好。")
        }
        .onAppear {
            if let storedLTR = ConversationModeLTR(rawValue: storedModeLTR) {
                modeLTR = storedLTR
            } else {
                showModeSheetLTR = true
            }
            if handsfreePercentLTR <= 0, modeLTR == .handsfreeLTR {
                modeLTR = .defaultModeLTR
                storedModeLTR = modeLTR.rawValue
            }
        }
        .onDisappear {
            recognizerLTR.resetLTR()
            speechLTR.stopLTR()
        }
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            Button {
                navigationLTR.popLTR()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 16, weight: .bold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("返回")
            VStack(alignment: .leading, spacing: 1) {
                Text("对话翻译")
                    .font(.system(size: 21, weight: .bold))
                Text(modeLTR.modeLTRTitle + (modeLTR == .handsfreeLTR ? " · 剩余 \(handsfreePercentLTR)%" : ""))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showModeSheetLTR = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "person.2.wave.2")
                    Text("模式")
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
            }
            .buttonStyle(.plain)
            Button {
                endConversationLTR()
            } label: {
                Text("结束")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 6)
    }

    private var languageBarLTR: some View {
        HStack(spacing: 8) {
            Button {
                showSourcePickerLTR = true
                activeSideLTR = true
            } label: {
                conversationLanguageLTR(flagLTR: sourceLanguageLTR.langLTRFlag, titleLTR: sourceLanguageLTR.langLTRName, activeLTR: activeSideLTR, labelLTR: "A")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            Button {
                showTargetPickerLTR = true
                activeSideLTR = false
            } label: {
                conversationLanguageLTR(flagLTR: targetLanguageLTR.langLTRFlag, titleLTR: targetLanguageLTR.langLTRName, activeLTR: !activeSideLTR, labelLTR: "B")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
        .padding(8)
        .ltrGlassCard(cornerLTR: 18)
    }

    private func conversationLanguageLTR(flagLTR: String, titleLTR: String, activeLTR: Bool, labelLTR: String) -> some View {
        HStack(spacing: 8) {
            Text(flagLTR).font(.system(size: 18))
            VStack(alignment: .leading, spacing: 0) {
                Text(labelLTR).font(.system(size: 8, weight: .bold)).foregroundStyle(.secondary)
                Text(titleLTR).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.75)
            }
            Spacer(minLength: 0)
            if activeLTR {
                Image(systemName: "mic.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(activeLTR ? themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR) : .clear)
        )
        .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private var emptyStateLTR: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2.wave.2.fill")
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.7))
            Text("面对面，轻松交流")
                .font(.system(size: 20, weight: .bold))
            Text("选择正在说话的一方，点击麦克风开始。译文会自动朗读。")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 38)
        .ltrGlassCard(cornerLTR: 22)
    }

    private func turnRowLTR(_ turnLTR: ConversationTurnLTR) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if turnLTR.wasSourceSpokenLTR {
                sourceBubbleLTR(turnLTR)
                Spacer(minLength: 32)
            } else {
                Spacer(minLength: 32)
                sourceBubbleLTR(turnLTR)
            }
        }
        .overlay(alignment: turnLTR.wasSourceSpokenLTR ? .bottomLeading : .bottomTrailing) {
            VStack(alignment: turnLTR.wasSourceSpokenLTR ? .leading : .trailing, spacing: 4) {
                Text(turnLTR.translatedTextLTR)
                    .font(.system(size: 16, weight: .medium))
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR))
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onTapGesture {
                        speechLTR.speakLTR(textLTRValue: turnLTR.translatedTextLTR, languageCodeLTR: turnLTR.wasSourceSpokenLTR ? turnLTR.targetCodeLTR : turnLTR.sourceCodeLTR)
                    }
                Text(turnLTR.wasSourceSpokenLTR ? "轻点朗读译文" : "译文")
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
            }
            .offset(y: 46)
        }
        .padding(.bottom, 58)
    }

    private func sourceBubbleLTR(_ turnLTR: ConversationTurnLTR) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(turnLTR.sourceTextLTR)
                .font(.system(size: 14))
                .foregroundStyle(.white)
            Text("语音输入")
                .font(.system(size: 8))
                .foregroundStyle(.white.opacity(0.62))
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(
            LinearGradient(
                colors: [
                    themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                    themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }

    private var bottomControlsLTR: some View {
        VStack(spacing: 8) {
            if volumeMonitorLTR.volumeLTR < 0.2 {
                HStack(spacing: 5) {
                    Image(systemName: "speaker.slash.fill")
                    Text("请调高音量，才能听到译文")
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrStatusWarning, schemeLTRValue: colorSchemeLTR))
            }
            HStack(spacing: 16) {
                Button {
                    activeSideLTR.toggle()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.left.arrow.right")
                        Text(activeSideLTR ? "A 说话" : "B 说话")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    toggleRecordingLTR()
                } label: {
                    ZStack {
                        Circle().fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.15)).frame(width: 82, height: 82)
                        Circle().fill(
                            LinearGradient(
                                colors: [
                                    themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                                    themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                        Image(systemName: recognizerLTR.isRecordingLTR ? "stop.fill" : "mic.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(isTranslatingLTR)
                .accessibilityLabel(recognizerLTR.isRecordingLTR ? "结束录音" : "开始录音")

                VStack(alignment: .leading, spacing: 2) {
                    Text(activeLanguageLTR.langLTRName)
                        .font(.system(size: 12, weight: .semibold))
                    Text(recognizerLTR.isRecordingLTR ? "正在聆听…" : "点击开始说话")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                .frame(width: 90, alignment: .leading)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.45)).frame(height: 0.5)
        }
    }

    private func toggleRecordingLTR() {
        if recognizerLTR.isRecordingLTR {
            recognizerLTR.stopLTR()
            return
        }
        guard !isTranslatingLTR else { return }
        errorMessageLTR = nil
        if modeLTR == .handsfreeLTR {
            if handsfreePercentLTR <= 0 {
                modeLTR = .defaultModeLTR
                storedModeLTR = modeLTR.rawValue
                errorMessageLTR = "自动对话额度已用完，已切换到手动对话"
            } else {
                handsfreePercentLTR = max(0, handsfreePercentLTR - 20)
            }
        }
        generationLTR += 1
        let generationLTRValue = generationLTR
        let languageCodeLTR = activeLanguageLTR.langLTRCode
        Task {
            let startedLTR = await recognizerLTR.startLTR(languageCodeLTR: languageCodeLTR)
            guard startedLTR else { return }
            while recognizerLTR.isRecordingLTR {
                try? await Task.sleep(nanoseconds: 120_000_000)
                if generationLTRValue != generationLTR { return }
            }
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard generationLTRValue == generationLTR else { return }
            let sourceTextLTR = recognizerLTR.transcriptLTR.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !sourceTextLTR.isEmpty else {
                await MainActor.run {
                    errorMessageLTR = "没有检测到语音，请再试一次"
                }
                return
            }
            await translateConversationTurnLTR(sourceTextLTR, spokenSourceLTR: activeSideLTR)
        }
    }

    @MainActor
    private func translateConversationTurnLTR(_ sourceTextLTR: String, spokenSourceLTR: Bool) async {
        guard !isTranslatingLTR else { return }
        isTranslatingLTR = true
        let fromCodeLTR = spokenSourceLTR ? sourceLanguageLTR.langLTRCode : targetLanguageLTR.langLTRCode
        let toCodeLTR = spokenSourceLTR ? targetLanguageLTR.langLTRCode : sourceLanguageLTR.langLTRCode
        do {
            let translatedLTR = try await appLTR.voiceFeatureLTR.translateLTRSpeech(
                sourceTextLTR,
                sourceLTRCode: fromCodeLTR,
                targetLTRCode: toCodeLTR
            )
            turnsLTR.append(
                ConversationTurnLTR(
                    sourceTextLTR: sourceTextLTR,
                    translatedTextLTR: translatedLTR.resultLTRTranslatedText,
                    sourceCodeLTR: fromCodeLTR,
                    targetCodeLTR: toCodeLTR,
                    wasSourceSpokenLTR: spokenSourceLTR
                )
            )
            isTranslatingLTR = false
            SoundLTR.playSuccessLTR()
            speechLTR.speakLTR(textLTRValue: translatedLTR.resultLTRTranslatedText, languageCodeLTR: toCodeLTR)
            if modeLTR == .handsfreeLTR {
                activeSideLTR.toggle()
            }
        } catch {
            isTranslatingLTR = false
            errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "翻译失败，请重试"
        }
    }

    private func endConversationLTR() {
        recognizerLTR.resetLTR()
        speechLTR.stopLTR()
        conversationEndedCountLTR += 1
        if !feedbackAppearedLTR, !turnsLTR.isEmpty {
            showFeedbackLTR = true
        } else if turnsLTR.isEmpty {
            navigationLTR.popLTR()
        }
    }
}

private struct ConversationModeLTRSheet: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @Binding var selectedModeLTR: ConversationModeLTR
    let onCloseLTR: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("选择对话模式")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.primary)
            modeCardLTR(.handsfreeLTR)
            modeCardLTR(.defaultModeLTR)
            LTRPrimaryButton(titleLTR: "继续", actionLTR: {
                onCloseLTR()
            })
            .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .background(LTRBackgroundView())
    }

    private func modeCardLTR(_ modeLTRValue: ConversationModeLTR) -> some View {
        Button {
            selectedModeLTR = modeLTRValue
        } label: {
            HStack(spacing: 13) {
                Image(systemName: modeLTRValue == .handsfreeLTR ? "waveform.badge.mic" : "hand.tap.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .frame(width: 44, height: 44)
                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(modeLTRValue.modeLTRTitle)
                        .font(.system(size: 15, weight: .semibold))
                    Text(modeLTRValue.modeLTRDescription)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                if selectedModeLTR == modeLTRValue {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                }
            }
            .padding(14)
            .ltrGlassCard(cornerLTR: 18)
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
