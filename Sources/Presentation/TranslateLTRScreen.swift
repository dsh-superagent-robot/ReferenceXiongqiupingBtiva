// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct TranslateLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    @State private var sourceCodeLTR = UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "auto"
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en"
    @State private var detectedSourceCodeLTR = ""
    @State private var activeTranslationTaskLTR: Task<Void, Never>?
    @State private var inputTextLTR = ""
    @State private var stateLTR: TranslateLTRState = .emptyLTR
    @State private var resultLTR: TranslationLTRResult?
    @State private var currentRecordIDLTR: UUID?
    @State private var isFavoriteLTR = false
    @State private var errorKindLTR: TranslateLTRErrorKind?
    @State private var errorMessageLTR: String?
    @State private var selectedModelLTR: TranslationLTRModel = TranslationLTRModel.defaultLTRModel
    @State private var showSourcePickerLTR = false
    @State private var showTargetPickerLTR = false
    @State private var showModelPickerLTR = false
    @State private var showWritingToolsLTR = false
    @State private var showExpandedLTR = false
    @State private var showMoreLTR = false
    @State private var suggestionsLTR: [String] = []
    @State private var isLoadingSuggestionsLTR = false
    @State private var alternativeLTR = ""
    @State private var isAlternativeLoadingLTR = false
    @State private var isContextLoadingLTR = false
    @State private var isTransliterationLoadingLTR = false
    @State private var isOnDeviceEnabledLTR = UserDefaults.standard.bool(forKey: "isOnDeviceTranslationEnabled")
    @State private var sharePayloadLTR: SharePayloadLTR?
    @State private var toastMessageLTR: String?
    @State private var didLoadSuggestionsLTR = false
    @State private var translationGenerationLTR = 0
    @State private var feedbackLTR: Bool?
    @State private var showOfflineLinkLTR = false
    @FocusState private var inputFocusedLTR: Bool

    private var sourceLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedSourceLTR(sourceCodeLTR)
    }

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    private var isBusyLTR: Bool {
        stateLTR == .translatingLTR || stateLTR == .regeneratingLTR
    }

    private var isOnDeviceReadyLTR: Bool {
        false
    }

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            languageBarLTR
            ScrollViewReader { proxyLTR in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        inputCardLTR
                        if !appLTR.networkMonitorLTR.isOnlineLTR || isOnDeviceEnabledLTR || showOfflineLinkLTR {
                            offlineCardLTR
                        }
                        if !suggestionsLTR.isEmpty && resultLTR == nil {
                            suggestionsViewLTR
                        }
                        resultSectionLTR
                        recentSectionLTR
                        Color.clear.frame(height: 12).id("bottomLTR")
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                }
                .scrollIndicators(.hidden)
                .onChange(of: resultLTR?.resultLTRTranslatedText) { _ in
                    withAnimation(.easeOut(duration: 0.25)) {
                        proxyLTR.scrollTo("bottomLTR", anchor: .bottom)
                    }
                }
            }
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom) {
            bottomBarLTR
        }
        .sheet(isPresented: $showSourcePickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择源语言",
                optionsLTR: LanguageLTRCatalog.sourceOptionsLTR,
                selectedCodeLTR: sourceCodeLTR
            ) { languageLTR in
                sourceCodeLTR = languageLTR.langLTRCode
                detectedSourceCodeLTR = ""
                UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
                resetResultForLanguageChangeLTR()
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
                resetResultForLanguageChangeLTR()
                Task { await loadSuggestionsLTR(forceLTR: true) }
            }
        }
        .sheet(isPresented: $showModelPickerLTR) {
            ModelPickerLTRSheet(selectedModelLTR: $selectedModelLTR) { modelLTR in
                selectedModelLTR = modelLTR
                UserDefaults.standard.set(modelLTR.rawValue, forKey: "translationModel")
            }
        }
        .fullScreenCover(isPresented: $showWritingToolsLTR) {
            WritingToolsLTRSheet(initialTextLTR: inputTextLTR) { writtenLTR in
                inputTextLTR = writtenLTR
                stateLTR = .overrideLTR
                resultLTR = nil
                currentRecordIDLTR = nil
                isFavoriteLTR = false
            }
            .environmentObject(themeLTR)
            .environmentObject(membershipLTR)
            .environmentObject(subscriptionLTR)
            .environmentObject(appLTR)
        }
        .fullScreenCover(isPresented: $showExpandedLTR) {
            if let resultLTR {
                ExpandedTranslationLTRScreen(
                    sourceTextLTR: inputTextLTR,
                    resultLTR: resultLTR,
                    sourceNameLTR: sourceLanguageLTR.isAutoLTR ? LanguageLTRCatalog.nameLTR(resultLTR.resultLTRDetectedSourceCode) : sourceLanguageLTR.langLTRName,
                    targetNameLTR: targetLanguageLTR.langLTRName
                )
                .environmentObject(themeLTR)
            }
        }
        .confirmationDialog("更多操作", isPresented: $showMoreLTR, titleVisibility: .visible) {
            if resultLTR != nil {
                Button("复制译文") { copyResultLTR() }
                Button("全屏查看") { showExpandedLTR = true }
                Button("分享") { shareResultLTR() }
                Button(isFavoriteLTR ? "取消收藏" : "加入收藏") { toggleFavoriteLTR() }
                Button("导出 PDF") { exportPDFLTR() }
            }
            Button("取消", role: .cancel) {}
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .overlay(alignment: .top) {
            if let toastMessageLTR {
                LTRHUDView(messageLTR: toastMessageLTR)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        Task {
                            try? await Task.sleep(nanoseconds: 1_800_000_000)
                            withAnimation { self.toastMessageLTR = nil }
                        }
                    }
            }
        }
        .task {
            selectedModelLTR = TranslationLTRModel(rawValue: UserDefaults.standard.string(forKey: "translationModel") ?? "") ?? .defaultLTRModel
            #if DEBUG
            let argumentsLTR = ProcessInfo.processInfo.arguments
            if let indexLTR = argumentsLTR.firstIndex(of: "-ltrPrefillText"), indexLTR + 1 < argumentsLTR.count {
                inputTextLTR = argumentsLTR[indexLTR + 1]
                if argumentsLTR.contains("-ltrAutoTranslate") {
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    translateLTR()
                }
            }
            #endif
            await loadSuggestionsLTR(forceLTR: false)
        }
        .onChange(of: inputTextLTR) { newValueLTR in
            if newValueLTR.count > 5000 {
                inputTextLTR = String(newValueLTR.prefix(5000))
            }
            if !newValueLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !isBusyLTR {
                stateLTR = .writingLTR
            } else if newValueLTR.isEmpty {
                stateLTR = .emptyLTR
            }
        }
        .onChange(of: speechLTR.isSpeakingLTR) { speakingLTR in
            if !speakingLTR, stateLTR == .speakingLTR {
                stateLTR = resultLTR == nil ? .emptyLTR : .translatedLTR
            }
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
                Text("翻译")
                    .font(.system(size: 22, weight: .bold))
                Text("在线与离线，都能马上翻译")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                showModelPickerLTR = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: selectedModelLTR.modelLTRSymbol)
                    Text(selectedModelLTR.modelLTRTitle)
                    if selectedModelLTR.modelLTRIsPremium && !membershipLTR.isProLTR {
                        Image(systemName: "lock.fill").font(.system(size: 8, weight: .bold))
                    }
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            Button {
                navigationLTR.navigateLTR(.historyLTR)
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("历史记录")
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private var languageBarLTR: some View {
        HStack(spacing: 8) {
            Button {
                showSourcePickerLTR = true
            } label: {
                languagePillLTR(
                    flagLTR: sourceLanguageLTR.isAutoLTR && !detectedSourceCodeLTR.isEmpty
                        ? (LanguageLTRCatalog.languageLTR(detectedSourceCodeLTR)?.langLTRFlag ?? sourceLanguageLTR.langLTRFlag)
                        : sourceLanguageLTR.langLTRFlag,
                    titleLTR: sourceLanguageLTR.isAutoLTR && !detectedSourceCodeLTR.isEmpty
                        ? LanguageLTRCatalog.nameLTR(detectedSourceCodeLTR)
                        : (sourceLanguageLTR.isAutoLTR ? "自动检测" : sourceLanguageLTR.langLTRName),
                    subtitleLTR: sourceLanguageLTR.isAutoLTR && !detectedSourceCodeLTR.isEmpty ? "检测结果" : "源语言"
                )
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)

            Button {
                swapLanguagesLTR()
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .frame(width: 38, height: 38)
                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("交换语言")

            Button {
                showTargetPickerLTR = true
            } label: {
                languagePillLTR(
                    flagLTR: targetLanguageLTR.langLTRFlag,
                    titleLTR: targetLanguageLTR.langLTRName,
                    subtitleLTR: "目标语言"
                )
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.5))
                .frame(height: 0.5)
        }
    }

    private func languagePillLTR(flagLTR: String, titleLTR: String, subtitleLTR: String) -> some View {
        HStack(spacing: 8) {
            Text(flagLTR).font(.system(size: 18))
            VStack(alignment: .leading, spacing: 0) {
                Text(subtitleLTR)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                Text(titleLTR)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Image(systemName: "chevron.down")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .ltrGlassCard(cornerLTR: 16)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var inputCardLTR: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("原文")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    membershipLTR.requestAccessLTR(featureLTRValue: .writingLTR, sourceLTRValue: "writing") {
                        showWritingToolsLTR = true
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                        Text("AI 改写")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR).opacity(0.12), in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    navigationLTR.pushLTR(.voiceLTR)
                } label: {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .frame(width: 30, height: 30)
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("语音输入")
            }

            ZStack(alignment: .topLeading) {
                if inputTextLTR.isEmpty {
                    Text("输入或粘贴需要翻译的文字")
                        .font(.system(size: 17))
                        .foregroundStyle(.secondary.opacity(0.7))
                        .padding(.top, 8)
                        .padding(.leading, 4)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $inputTextLTR)
                    .font(.system(size: 18))
                    .lineSpacing(3)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 122, maxHeight: 190)
                    .focused($inputFocusedLTR)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(false)
            }

            HStack(spacing: 14) {
                Button {
                    pasteLTR()
                } label: {
                    Label("粘贴", systemImage: "doc.on.clipboard")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                }
                .buttonStyle(.plain)
                if !inputTextLTR.isEmpty {
                    Button {
                        inputTextLTR = ""
                        inputFocusedLTR = false
                    } label: {
                        Label("清空", systemImage: "xmark.circle")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Text("\(inputTextLTR.count)/5000")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(inputTextLTR.count > 4800 ? themeLTR.colorLTR(.ltrStatusWarning, schemeLTRValue: colorSchemeLTR) : .secondary)
            }
            if let errorMessageLTR {
                LTRInlineError(messageLTR: errorMessageLTR)
                if showOfflineLinkLTR {
                    Button("去下载离线语言包") {
                        navigationLTR.pushLTR(.offlineLTR)
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                }
            }
        }
        .padding(16)
        .ltrGlassCard(cornerLTR: 22)
    }

    private var offlineCardLTR: some View {
        HStack(spacing: 10) {
            Image(systemName: "arrow.down.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR))
            VStack(alignment: .leading, spacing: 2) {
                Text("离线翻译")
                    .font(.system(size: 13, weight: .semibold))
                Text(isOnDeviceEnabledLTR ? "已开启，优先使用端上语言包" : "无网络时仍可翻译已下载语言")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: $isOnDeviceEnabledLTR)
                .labelsHidden()
                .tint(themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR))
                .onChange(of: isOnDeviceEnabledLTR) { newValueLTR in
                    UserDefaults.standard.set(newValueLTR, forKey: "isOnDeviceTranslationEnabled")
                }
            Button {
                navigationLTR.pushLTR(.offlineLTR)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR).opacity(0.09))
        )
    }

    private var suggestionsViewLTR: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("试试这些")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                if isLoadingSuggestionsLTR {
                    ProgressView().scaleEffect(0.7)
                }
                Spacer()
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(suggestionsLTR, id: \.self) { suggestionLTR in
                        HStack(spacing: 0) {
                            Button {
                                inputTextLTR = suggestionLTR
                                translateLTR()
                            } label: {
                                Text(suggestionLTR)
                                    .font(.system(size: 12, weight: .medium))
                                    .padding(.leading, 11)
                                    .padding(.vertical, 8)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Button {
                                if isBusyLTR { return }
                                inputTextLTR = suggestionLTR
                                inputFocusedLTR = true
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 10, weight: .bold))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 8)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var resultSectionLTR: some View {
        if isBusyLTR {
            HStack {
                LTRLoadingBanner(messageLTR: stateLTR == .regeneratingLTR ? "正在重新生成译文…" : "正在翻译…")
                Spacer()
            }
        }
        if let resultLTR {
            resultCardLTR(resultLTR)
        }
    }

    private func resultCardLTR(_ resultLTRValue: TranslationLTRResult) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(targetLanguageLTR.langLTRFlag) \(targetLanguageLTR.langLTRName)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    if let detectedLTR = resultLTRValue.resultLTRDetectedSourceCode.isEmpty ? nil : resultLTRValue.resultLTRDetectedSourceCode {
                        Text("检测到 \(LanguageLTRCatalog.nameLTR(detectedLTR))")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button {
                    if speechLTR.isSpeakingLTR {
                        speechLTR.stopLTR()
                    } else {
                        speechLTR.speakLTR(textLTRValue: resultLTRValue.resultLTRTranslatedText, languageCodeLTR: targetCodeLTR)
                    }
                } label: {
                    Image(systemName: speechLTR.isSpeakingLTR ? "stop.fill" : "play.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .frame(width: 34, height: 34)
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(speechLTR.isSpeakingLTR ? "停止朗读" : "朗读译文")
            }

            Text(resultLTRValue.resultLTRTranslatedText)
                .font(.system(size: 20, weight: .medium))
                .lineSpacing(4)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)

            if !resultLTRValue.resultLTRTransliteration.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "textformat.abc")
                        .font(.system(size: 11))
                        .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
                    Text(resultLTRValue.resultLTRTransliteration)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            } else if isTransliterationLoadingLTR {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.65)
                    Text("正在生成音译…").font(.system(size: 10)).foregroundStyle(.secondary)
                }
            }

            if !resultLTRValue.resultLTRMeaning.isEmpty {
                Text(resultLTRValue.resultLTRMeaning)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .padding(.top, 1)
            }

            if isContextLoadingLTR {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.65)
                    Text("正在加载语境信息…").font(.system(size: 10)).foregroundStyle(.secondary)
                }
            } else if !resultLTRValue.resultLTRContexts.isEmpty {
                VStack(spacing: 7) {
                    ForEach(resultLTRValue.resultLTRContexts) { itemLTR in
                        contextItemLTR(itemLTR)
                    }
                }
            }

            if !alternativeLTR.isEmpty {
                VStack(alignment: .leading, spacing: 7) {
                    Text("备选译文")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
                    Text(alternativeLTR)
                        .font(.system(size: 15))
                    HStack {
                        Button("使用此译文") {
                            useAlternativeLTR()
                        }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        Spacer()
                        Button("关闭") { alternativeLTR = "" }
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(11)
                .background(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            Text("AI 生成内容可能不准确，请核对后再使用。")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                resultIconButtonLTR("doc.on.doc", "复制") { copyResultLTR() }
                resultIconButtonLTR("rectangle.expand.vertical", "展开") { showExpandedLTR = true }
                resultIconButtonLTR("square.and.arrow.up", "分享") { shareResultLTR() }
                resultIconButtonLTR(isFavoriteLTR ? "heart.fill" : "heart", isFavoriteLTR ? "已收藏" : "收藏") { toggleFavoriteLTR() }
                Spacer()
                Button {
                    membershipLTR.requestAccessLTR(featureLTRValue: .aiTranslateLTR, sourceLTRValue: "alternative") {
                        loadAlternativeLTR()
                    }
                } label: {
                    HStack(spacing: 4) {
                        if isAlternativeLoadingLTR { ProgressView().scaleEffect(0.6) }
                        Text("换个说法")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.11), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isAlternativeLoadingLTR)
            }

            HStack(spacing: 12) {
                Text(feedbackLTR == true ? "感谢反馈" : "这个译文有帮助吗？")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                Button {
                    feedbackLTR = true
                } label: {
                    Image(systemName: feedbackLTR == true ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                Button {
                    feedbackLTR = false
                } label: {
                    Image(systemName: feedbackLTR == false ? "hand.thumbsdown.fill" : "hand.thumbsdown")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .foregroundStyle(.secondary)
        }
        .padding(17)
        .ltrGlassCard(cornerLTR: 22)
    }

    private func contextItemLTR(_ itemLTR: ContextualInfoLTRItem) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Image(systemName: itemLTR.itemLTRCategory.categoryLTRSymbol)
                    .font(.system(size: 10))
                Text(itemLTR.itemLTRCategory.categoryLTRTitle)
                    .font(.system(size: 10, weight: .semibold))
                Spacer()
            }
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            if let errorLTR = itemLTR.itemLTRError {
                Text(errorLTR).font(.system(size: 10)).foregroundStyle(.secondary)
            } else {
                ForEach(itemLTR.itemLTRRows) { rowLTR in
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(Array(rowLTR.rowLTRColumns.enumerated()), id: \.offset) { pairLTR in
                            Text(pairLTR.element)
                                .font(.system(size: 11, weight: pairLTR.offset == 0 ? .semibold : .regular))
                                .foregroundStyle(pairLTR.offset == 0 ? .primary : .secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Image(systemName: "chevron.right")
                            .font(.system(size: 7, weight: .bold))
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR))
        )
    }

    private func resultIconButtonLTR(_ symbolLTR: String, _ titleLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            VStack(spacing: 3) {
                Image(systemName: symbolLTR).font(.system(size: 13, weight: .medium))
                Text(titleLTR).font(.system(size: 8, weight: .medium))
            }
            .foregroundStyle(.secondary)
            .frame(minWidth: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var recentSectionLTR: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !appLTR.recentRecordsLTR.isEmpty {
                HStack {
                    Text("最近记录")
                        .font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Button("全部") { navigationLTR.navigateLTR(.historyLTR) }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                }
                ForEach(appLTR.recentRecordsLTR.prefix(3)) { recordLTR in
                    Button {
                        loadRecordLTR(recordLTR)
                    } label: {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(recordLTR.recordLTRSourceName) → \(recordLTR.recordLTRTargetName)")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(.secondary)
                                Text(recordLTR.recordLTRSourceText)
                                    .font(.system(size: 12))
                                    .lineLimit(1)
                                Text(recordLTR.recordLTRTargetText)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.left")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(11)
                        .ltrGlassCard(cornerLTR: 14)
                        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 4)
    }

    private var bottomBarLTR: some View {
        VStack(spacing: 9) {
            HStack(spacing: 12) {
                bottomIconLTR("camera.viewfinder", "相机") {
                    navigationLTR.pushLTR(.cameraLTR)
                }
                bottomIconLTR("doc.on.clipboard", "粘贴") { pasteLTR() }
                bottomIconLTR("ellipsis.circle", "更多") { showMoreLTR = true }
                bottomIconLTR(speechLTR.isSpeakingLTR ? "stop.circle.fill" : "play.circle", "朗读") {
                    if speechLTR.isSpeakingLTR {
                        speechLTR.stopLTR()
                    } else if let resultLTR {
                        speechLTR.speakLTR(textLTRValue: resultLTR.resultLTRTranslatedText, languageCodeLTR: targetCodeLTR)
                    } else {
                        toastMessageLTR = "还没有可朗读的译文"
                    }
                }
                Spacer()
                if stateLTR == .speakingLTR {
                    Text("朗读中").font(.system(size: 10)).foregroundStyle(.secondary)
                }
            }
            LTRPrimaryButton(
                titleLTR: isBusyLTR ? "翻译中…" : "翻译",
                symbolLTR: "arrow.right.circle.fill",
                isLoadingLTR: isBusyLTR,
                isEnabledLTR: !inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                actionLTR: translateLTR
            )
        }
        .padding(.horizontal, 18)
        .padding(.top, 9)
        .padding(.bottom, 4)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.45)).frame(height: 0.5)
        }
    }

    private func bottomIconLTR(_ symbolLTR: String, _ titleLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            VStack(spacing: 2) {
                Image(systemName: symbolLTR).font(.system(size: 17, weight: .medium))
                Text(titleLTR).font(.system(size: 8, weight: .medium))
            }
            .foregroundStyle(.secondary)
            .frame(width: 44, height: 38)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func swapLanguagesLTR() {
        if sourceCodeLTR == "auto" {
            sourceCodeLTR = targetCodeLTR
            targetCodeLTR = "en"
        } else {
            let temporaryLTR = sourceCodeLTR
            sourceCodeLTR = targetCodeLTR
            targetCodeLTR = temporaryLTR
        }
        UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
        UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
        resetResultForLanguageChangeLTR()
        Task { await loadSuggestionsLTR(forceLTR: true) }
    }

    private func resetResultForLanguageChangeLTR() {
        resultLTR = nil
        currentRecordIDLTR = nil
        isFavoriteLTR = false
        alternativeLTR = ""
        detectedSourceCodeLTR = ""
        stateLTR = inputTextLTR.isEmpty ? .emptyLTR : .writingLTR
    }

    private func translateLTR() {
        let trimmedLTR = inputTextLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTR.isEmpty, !isBusyLTR else { return }
        guard sourceCodeLTR != targetCodeLTR else {
            stateLTR = .sourceAndTargetEqualLTR
            errorKindLTR = .noLangInformedLTR
            errorMessageLTR = "源语言和目标语言不能相同"
            return
        }
        let preferOfflineLTR = isOnDeviceEnabledLTR || !appLTR.networkMonitorLTR.isOnlineLTR
        if preferOfflineLTR && sourceCodeLTR == "auto" {
            stateLTR = .failedLTR
            errorKindLTR = .noLanguageIdentifiedLTR
            errorMessageLTR = "离线翻译暂不支持自动检测，请手动选择源语言"
            return
        }
        inputFocusedLTR = false
        errorMessageLTR = nil
        errorKindLTR = nil
        showOfflineLinkLTR = false
        stateLTR = .translatingLTR
        alternativeLTR = ""
        resultLTR = nil
        currentRecordIDLTR = nil
        isFavoriteLTR = false
        feedbackLTR = nil
        activeTranslationTaskLTR?.cancel()
        translationGenerationLTR += 1
        let generationLTR = translationGenerationLTR
        let requestLTR = TranslationLTRRequest(
            requestLTRText: trimmedLTR,
            requestLTRSourceCode: sourceCodeLTR,
            requestLTRTargetCode: targetCodeLTR,
            requestLTRModel: selectedModelLTR,
            requestLTRPreferOffline: preferOfflineLTR,
            requestLTRTextSource: "text"
        )
        activeTranslationTaskLTR = Task {
            do {
                let translatedLTR = try await appLTR.translationsFeatureLTR.translateLTR(requestLTR)
                guard generationLTR == translationGenerationLTR, !Task.isCancelled else { return }
                await MainActor.run {
                    detectedSourceCodeLTR = translatedLTR.resultLTRDetectedSourceCode
                    resultLTR = translatedLTR
                    stateLTR = translatedLTR.resultLTRTranslatedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .emptyTranslationLTR : .translatedLTR
                    if translatedLTR.resultLTRTranslatedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        errorMessageLTR = AppLTRError.emptyLTRTranslation.localizedDescription
                    } else {
                        SoundLTR.playSuccessLTR()
                    }
                }
                await persistResultLTR(translatedLTR, generationLTR: generationLTR)
                if !preferOfflineLTR {
                    await loadAIExtrasLTR(translatedLTR, generationLTR: generationLTR)
                }
            } catch {
                guard generationLTR == translationGenerationLTR, !Task.isCancelled else { return }
                let kindLTR = TranslateLTRErrorKind.fromLTR(error)
                await MainActor.run {
                    stateLTR = kindLTR == .timeoutLTR ? .timeoutLTR : .failedLTR
                    errorKindLTR = kindLTR
                    errorMessageLTR = kindLTR.messageLTR
                    showOfflineLinkLTR = preferOfflineLTR && (kindLTR == .translationErrorLTR || kindLTR == .downloadErrorLTR)
                }
            }
        }
    }

    @MainActor
    private func persistResultLTR(_ translatedLTR: TranslationLTRResult, generationLTR: Int) async {
        guard generationLTR == translationGenerationLTR else { return }
        let detectedCodeLTR = translatedLTR.resultLTRDetectedSourceCode.isEmpty
            ? (sourceCodeLTR == "auto" ? "en" : sourceCodeLTR)
            : translatedLTR.resultLTRDetectedSourceCode
        let sourceNameLTR = LanguageLTRCatalog.nameLTR(detectedCodeLTR)
        let recordLTRValue = TranslationsLTRRecord(
            id: UUID(),
            recordLTRSourceText: inputTextLTR,
            recordLTRTargetText: translatedLTR.resultLTRTranslatedText,
            recordLTRTransliteration: translatedLTR.resultLTRTransliteration,
            recordLTRMeaning: translatedLTR.resultLTRMeaning,
            recordLTRSourceLanguageCode: detectedCodeLTR,
            recordLTRTargetLanguageCode: targetCodeLTR,
            recordLTRSourceName: sourceNameLTR,
            recordLTRTargetName: targetLanguageLTR.langLTRName,
            recordLTRTextSource: "text",
            recordLTRVoiceSource: "",
            recordLTRCategory: "",
            recordLTRIsFavorite: false,
            recordLTRDateCreate: Date(),
            recordLTRDateUpdate: Date()
        )
        currentRecordIDLTR = recordLTRValue.id
        isFavoriteLTR = false
        do {
            _ = try await appLTR.saveLTRRecord(recordLTRValue)
        } catch {
            // The visible translation remains valid even when local persistence fails.
        }
    }

    private func loadAIExtrasLTR(_ translatedLTR: TranslationLTRResult, generationLTR: Int) async {
        let detectedCodeLTR = translatedLTR.resultLTRDetectedSourceCode.isEmpty ? sourceCodeLTR : translatedLTR.resultLTRDetectedSourceCode
        let contextualEnabledLTR = UserDefaults.standard.object(forKey: "isAiContextualizationEnabled") == nil
            ? true
            : UserDefaults.standard.bool(forKey: "isAiContextualizationEnabled")
        let transliterationEnabledLTR = UserDefaults.standard.object(forKey: "isAiTransliterationEnabled") == nil
            ? true
            : UserDefaults.standard.bool(forKey: "isAiTransliterationEnabled")
        if transliterationEnabledLTR, membershipLTR.consumeLTR(.aiTranslateLTR) {
            await MainActor.run { isTransliterationLoadingLTR = true }
            do {
                let valueLTR = try await appLTR.translationsFeatureLTR.transliterateLTR(
                    sourceLTRText: inputTextLTR,
                    translatedLTRText: translatedLTR.resultLTRTranslatedText,
                    sourceLTRCode: detectedCodeLTR,
                    targetLTRCode: targetCodeLTR
                )
                await MainActor.run {
                    guard generationLTR == translationGenerationLTR, var currentLTR = resultLTR else { return }
                    currentLTR.resultLTRTransliteration = valueLTR
                    resultLTR = currentLTR
                    isTransliterationLoadingLTR = false
                }
                if let recordLTR = currentRecordLTRValue() {
                    var updatedLTR = recordLTR
                    updatedLTR.recordLTRTransliteration = valueLTR
                    _ = try? await appLTR.saveLTRRecord(updatedLTR)
                }
            } catch {
                await MainActor.run { isTransliterationLoadingLTR = false }
            }
        }
        if contextualEnabledLTR, membershipLTR.consumeLTR(.contextualLTR) {
            await MainActor.run { isContextLoadingLTR = true }
            do {
                let itemsLTR = try await appLTR.translationsFeatureLTR.contextualInfoLTR(
                    sourceLTRText: inputTextLTR,
                    translatedLTRText: translatedLTR.resultLTRTranslatedText,
                    sourceLTRCode: detectedCodeLTR,
                    targetLTRCode: targetCodeLTR
                )
                let meaningLTRValue = itemsLTR.first { $0.itemLTRCategory == .meaningLTR }?.itemLTRRows.first?.rowLTRColumns.last ?? ""
                await MainActor.run {
                    guard generationLTR == translationGenerationLTR, var currentLTR = resultLTR else { return }
                    currentLTR.resultLTRContexts = itemsLTR
                    if !meaningLTRValue.isEmpty { currentLTR.resultLTRMeaning = meaningLTRValue }
                    resultLTR = currentLTR
                    isContextLoadingLTR = false
                }
                if !meaningLTRValue.isEmpty, let recordLTR = currentRecordLTRValue() {
                    var updatedLTR = recordLTR
                    updatedLTR.recordLTRMeaning = meaningLTRValue
                    _ = try? await appLTR.saveLTRRecord(updatedLTR)
                }
            } catch {
                await MainActor.run { isContextLoadingLTR = false }
            }
        }
    }

    private func currentRecordLTRValue() -> TranslationsLTRRecord? {
        guard let currentRecordIDLTR else { return nil }
        return appLTR.recentRecordsLTR.first { $0.id == currentRecordIDLTR }
    }

    private func loadAlternativeLTR() {
        guard let resultLTR, !isAlternativeLoadingLTR else { return }
        let detectedCodeLTR = resultLTR.resultLTRDetectedSourceCode.isEmpty ? sourceCodeLTR : resultLTR.resultLTRDetectedSourceCode
        isAlternativeLoadingLTR = true
        Task {
            do {
                let valueLTR = try await appLTR.translationsFeatureLTR.alternativeLTR(
                    sourceLTRText: inputTextLTR,
                    translatedLTRText: resultLTR.resultLTRTranslatedText,
                    sourceLTRCode: detectedCodeLTR,
                    targetLTRCode: targetCodeLTR
                )
                await MainActor.run {
                    alternativeLTR = valueLTR
                    isAlternativeLoadingLTR = false
                }
            } catch {
                await MainActor.run {
                    isAlternativeLoadingLTR = false
                    toastMessageLTR = (error as? LocalizedError)?.errorDescription ?? "生成备选译文失败"
                }
            }
        }
    }

    private func useAlternativeLTR() {
        guard var currentLTR = resultLTR, !alternativeLTR.isEmpty else { return }
        currentLTR.resultLTRTranslatedText = alternativeLTR
        resultLTR = currentLTR
        alternativeLTR = ""
        stateLTR = .regeneratedLTR
        if let recordLTR = currentRecordLTRValue() {
            var updatedLTR = recordLTR
            updatedLTR.recordLTRTargetText = currentLTR.resultLTRTranslatedText
            Task { _ = try? await appLTR.saveLTRRecord(updatedLTR) }
        }
    }

    private func loadSuggestionsLTR(forceLTR: Bool) async {
        guard forceLTR || !didLoadSuggestionsLTR else { return }
        didLoadSuggestionsLTR = true
        suggestionsLTR = localSuggestionsLTR()
        isLoadingSuggestionsLTR = true
        do {
            let valuesLTR = try await appLTR.translationsFeatureLTR.suggestionsLTR(preferredLTRCode: targetCodeLTR)
            await MainActor.run {
                suggestionsLTR = valuesLTR
                isLoadingSuggestionsLTR = false
            }
        } catch {
            await MainActor.run { isLoadingSuggestionsLTR = false }
        }
    }

    private func localSuggestionsLTR() -> [String] {
        switch targetCodeLTR {
        case "zh": return ["早上好", "今天天气怎么样", "附近有餐厅吗", "请帮我点一杯咖啡", "这个多少钱"]
        case "ja": return ["おはようございます", "今日の天気は？", "近くにレストランはありますか", "コーヒーをください", "これはいくらですか"]
        case "es": return ["Buenos días", "¿Cómo está el clima?", "¿Hay un restaurante cerca?", "Un café, por favor", "¿Cuánto cuesta esto?"]
        case "fr": return ["Bonjour", "Quel temps fait-il ?", "Y a-t-il un restaurant près d'ici ?", "Un café, s'il vous plaît", "Combien ça coûte ?"]
        default: return ["Good morning", "How is the weather today?", "Any restaurants nearby?", "Coffee, please", "How much is this?"]
        }
    }

    private func pasteLTR() {
        guard let textLTR = UIPasteboard.general.string, !textLTR.isEmpty else {
            toastMessageLTR = "剪贴板中没有可粘贴的文本"
            return
        }
        inputTextLTR = textLTR
        inputFocusedLTR = true
    }

    private func copyResultLTR() {
        guard let resultLTR else { return }
        UIPasteboard.general.string = resultLTR.resultLTRTranslatedText
        toastMessageLTR = "译文已复制"
    }

    private func shareResultLTR() {
        guard let resultLTR else { return }
        let textLTR = "\(inputTextLTR)\n\n\(resultLTR.resultLTRTranslatedText)"
        sharePayloadLTR = SharePayloadLTR(itemsLTR: [textLTR])
    }

    private func exportPDFLTR() {
        guard let resultLTR else { return }
        do {
            let urlLTR = try PDFLTRExporter.exportLTR(
                groupLTRValue: PDFTranslationGroupLTR(
                    languagePairTitleLTR: "\(sourceLanguageLTR.langLTRName) → \(targetLanguageLTR.langLTRName)",
                    pdfTranslationsLTR: [inputTextLTR],
                    sourceTextLTR: [inputTextLTR],
                    targetTextLTR: [resultLTR.resultLTRTranslatedText]
                ),
                titleLTRValue: "实时翻译-\(sourceLanguageLTR.langLTRName)-\(targetLanguageLTR.langLTRName)"
            )
            sharePayloadLTR = SharePayloadLTR(itemsLTR: [urlLTR])
        } catch {
            toastMessageLTR = "导出 PDF 失败，请稍后重试"
        }
    }

    private func toggleFavoriteLTR() {
        guard let currentRecordIDLTR else {
            toastMessageLTR = "请先完成一次翻译"
            return
        }
        let nextValueLTR = !isFavoriteLTR
        isFavoriteLTR = nextValueLTR
        Task {
            _ = try? await appLTR.toggleFavoriteLTR(currentRecordIDLTR)
        }
    }

    private func loadRecordLTR(_ recordLTR: TranslationsLTRRecord) {
        inputTextLTR = recordLTR.recordLTRSourceText
        sourceCodeLTR = recordLTR.recordLTRSourceLanguageCode
        targetCodeLTR = recordLTR.recordLTRTargetLanguageCode
        currentRecordIDLTR = recordLTR.id
        isFavoriteLTR = recordLTR.recordLTRIsFavorite
        resultLTR = TranslationLTRResult(
            resultLTRTranslatedText: recordLTR.recordLTRTargetText,
            resultLTRDetectedSourceCode: recordLTR.recordLTRSourceLanguageCode,
            resultLTRTransliteration: recordLTR.recordLTRTransliteration,
            resultLTRMeaning: recordLTR.recordLTRMeaning,
            resultLTRContexts: [],
            resultLTRUsedOffline: false,
            resultLTRModel: selectedModelLTR
        )
        stateLTR = .translatedLTR
        alternativeLTR = ""
        errorMessageLTR = nil
    }
}
