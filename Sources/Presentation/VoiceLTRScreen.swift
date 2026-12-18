// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct VoiceLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @StateObject private var recognizerLTR = SpeechLTRRecognizer()
    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    @State private var sourceCodeLTR = UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "zh"
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en"
    @State private var showSourcePickerLTR = false
    @State private var showTargetPickerLTR = false
    @State private var resultLTR: TranslationLTRResult?
    @State private var isTranslatingLTR = false
    @State private var errorMessageLTR: String?
    @State private var pulseLTR = false
    @State private var sessionGenerationLTR = 0

    private var effectiveSourceLTR: LanguageLTR {
        let codeLTR = sourceCodeLTR == "auto" ? "zh" : sourceCodeLTR
        return LanguageLTRCatalog.normalizedSourceLTR(codeLTR)
    }

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "语音翻译", subtitleLTR: "说出想说的话，立即翻译")
            ScrollView {
                VStack(spacing: 18) {
                    languageBarLTR
                    voiceStageLTR
                    if let resultLTR {
                        resultCardLTR(resultLTR)
                    }
                    if let permissionMessageLTR = recognizerLTR.permissionMessageLTR {
                        permissionCardLTR(permissionMessageLTR)
                    }
                    if let errorLTR = errorMessageLTR ?? recognizerLTR.errorMessageLTR {
                        LTRInlineError(messageLTR: errorLTR)
                    }
                    if !recognizerLTR.transcriptLTR.isEmpty {
                        transcriptCardLTR
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showSourcePickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择源语言",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: effectiveSourceLTR.langLTRCode
            ) { languageLTR in
                sourceCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
                recognizerLTR.resetLTR()
                resultLTR = nil
            }
        }
        .sheet(isPresented: $showTargetPickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择目标语言",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
                resultLTR = nil
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
                pulseLTR = true
            }
        }
        .onDisappear {
            recognizerLTR.resetLTR()
            speechLTR.stopLTR()
        }
    }

    private var languageBarLTR: some View {
        HStack(spacing: 8) {
            Button {
                showSourcePickerLTR = true
            } label: {
                languagePillLTR(effectiveSourceLTR.langLTRFlag, effectiveSourceLTR.langLTRName, "源语言")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            Button {
                showTargetPickerLTR = true
            } label: {
                languagePillLTR(targetLanguageLTR.langLTRFlag, targetLanguageLTR.langLTRName, "目标语言")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
    }

    private func languagePillLTR(_ flagLTR: String, _ titleLTR: String, _ subtitleLTR: String) -> some View {
        HStack(spacing: 8) {
            Text(flagLTR).font(.system(size: 18))
            VStack(alignment: .leading, spacing: 0) {
                Text(subtitleLTR).font(.system(size: 9)).foregroundStyle(.secondary)
                Text(titleLTR).font(.system(size: 14, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.75)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold)).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .ltrGlassCard(cornerLTR: 16)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var voiceStageLTR: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.1))
                    .frame(width: 200, height: 200)
                    .scaleEffect(recognizerLTR.isRecordingLTR && pulseLTR ? 1.12 : 1)
                Circle()
                    .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.16))
                    .frame(width: 156, height: 156)
                    .scaleEffect(recognizerLTR.isRecordingLTR && pulseLTR ? 1.08 : 1)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                                themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 112, height: 112)
                Image(systemName: recognizerLTR.isRecordingLTR ? "waveform" : "mic.fill")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(height: 214)
            .onTapGesture { toggleRecordingLTR() }
            Text(recognizerLTR.isRecordingLTR ? "正在聆听，说完后点击结束" : "点击麦克风开始说话")
                .font(.system(size: 14, weight: .semibold))
            Text(recognizerLTR.isRecordingLTR ? "请尽量靠近麦克风，吐字清晰" : "支持中文、英语等常用语言")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            LTRPrimaryButton(
                titleLTR: recognizerLTR.isRecordingLTR ? "结束并翻译" : "开始说话",
                symbolLTR: recognizerLTR.isRecordingLTR ? "stop.fill" : "mic.fill",
                isLoadingLTR: recognizerLTR.isStartingLTR || isTranslatingLTR,
                isEnabledLTR: !isTranslatingLTR,
                actionLTR: toggleRecordingLTR
            )
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .ltrGlassCard(cornerLTR: 26)
    }

    private var transcriptCardLTR: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("识别文本")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("复制") {
                    UIPasteboard.general.string = recognizerLTR.transcriptLTR
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            }
            Text(recognizerLTR.transcriptLTR)
                .font(.system(size: 17, weight: .medium))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(15)
        .ltrGlassCard(cornerLTR: 18)
    }

    private func resultCardLTR(_ resultLTRValue: TranslationLTRResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(targetLanguageLTR.langLTRName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                Spacer()
                Button {
                    if speechLTR.isSpeakingLTR {
                        speechLTR.stopLTR()
                    } else {
                        speechLTR.speakLTR(textLTRValue: resultLTRValue.resultLTRTranslatedText, languageCodeLTR: targetCodeLTR)
                    }
                } label: {
                    Image(systemName: speechLTR.isSpeakingLTR ? "stop.fill" : "play.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .frame(width: 32, height: 32)
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                }
                .buttonStyle(.plain)
            }
            Text(resultLTRValue.resultLTRTranslatedText)
                .font(.system(size: 19, weight: .medium))
                .lineSpacing(4)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("AI 生成内容可能不准确，请核对后再使用。")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .ltrGlassCard(cornerLTR: 20)
    }

    private func permissionCardLTR(_ messageLTR: String) -> some View {
        VStack(spacing: 10) {
            Text(messageLTR)
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
            Button("前往系统设置") {
                if let urlLTR = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(urlLTR)
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .ltrGlassCard(cornerLTR: 16)
    }

    private func toggleRecordingLTR() {
        if recognizerLTR.isRecordingLTR {
            recognizerLTR.stopLTR()
            return
        }
        guard !isTranslatingLTR else { return }
        errorMessageLTR = nil
        resultLTR = nil
        sessionGenerationLTR += 1
        let generationLTR = sessionGenerationLTR
        let codeSourceLTR = effectiveSourceLTR.langLTRCode
        Task {
            let startedLTR = await recognizerLTR.startLTR(languageCodeLTR: codeSourceLTR)
            guard startedLTR else { return }
            await watchRecordingLTR(generationLTR: generationLTR)
        }
    }

    private func watchRecordingLTR(generationLTR: Int) async {
        while recognizerLTR.isRecordingLTR {
            try? await Task.sleep(nanoseconds: 120_000_000)
            if generationLTR != sessionGenerationLTR { return }
        }
        try? await Task.sleep(nanoseconds: 500_000_000)
        guard generationLTR == sessionGenerationLTR else { return }
        let textLTR = recognizerLTR.transcriptLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textLTR.isEmpty else {
            if recognizerLTR.errorMessageLTR == nil {
                errorMessageLTR = "没有检测到语音，请再试一次"
            }
            return
        }
        await translateTranscriptLTR(textLTR)
    }

    @MainActor
    private func translateTranscriptLTR(_ textLTR: String) async {
        guard !isTranslatingLTR else { return }
        isTranslatingLTR = true
        errorMessageLTR = nil
        do {
            let translatedLTR = try await appLTR.voiceFeatureLTR.translateLTRSpeech(
                textLTR,
                sourceLTRCode: effectiveSourceLTR.langLTRCode,
                targetLTRCode: targetCodeLTR
            )
            resultLTR = translatedLTR
            isTranslatingLTR = false
            SoundLTR.playSuccessLTR()
            speechLTR.speakLTR(textLTRValue: translatedLTR.resultLTRTranslatedText, languageCodeLTR: targetCodeLTR)
            let recordLTRValue = TranslationsLTRRecord(
                id: UUID(),
                recordLTRSourceText: textLTR,
                recordLTRTargetText: translatedLTR.resultLTRTranslatedText,
                recordLTRTransliteration: "",
                recordLTRMeaning: "",
                recordLTRSourceLanguageCode: effectiveSourceLTR.langLTRCode,
                recordLTRTargetLanguageCode: targetCodeLTR,
                recordLTRSourceName: effectiveSourceLTR.langLTRName,
                recordLTRTargetName: targetLanguageLTR.langLTRName,
                recordLTRTextSource: "voice",
                recordLTRVoiceSource: "speech",
                recordLTRCategory: "",
                recordLTRIsFavorite: false,
                recordLTRDateCreate: Date(),
                recordLTRDateUpdate: Date()
            )
            _ = try? await appLTR.saveLTRRecord(recordLTRValue)
        } catch {
            isTranslatingLTR = false
            errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "翻译失败，请重试"
        }
    }
}
