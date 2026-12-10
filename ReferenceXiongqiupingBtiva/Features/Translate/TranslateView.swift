import SwiftUI
import UIKit

struct TranslateView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var store = TranslationStore.shared
    @ObservedObject private var network = NetworkMonitor.shared
    @ObservedObject private var vm = TranslationViewModel.shared
    @EnvironmentObject private var router: AppRouter

    @State private var showVoiceSheet = false
    @State private var showWritingTools = false
    @State private var showModelSelector = false
    @State private var showExpanded = false
    @State private var shareItems: [Any] = []
    @State private var showShareSheet = false
    @State private var showMoreDialog = false
    @State private var showClearConfirm = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(
                title: "翻译",
                subtitle: "\(vm.sourceLanguage.name) → \(vm.targetLanguage.name)",
                trailing: AnyView(
                    HStack(spacing: 8) {
                        CircleIconButton(icon: "clock.arrow.circlepath", size: 40) {
                            router.open(.history)
                        }
                        CircleIconButton(icon: vm.isFavorite ? "star.fill" : "star", size: 40, tint: vm.isFavorite ? theme.warning : nil) {
                            vm.toggleFavorite()
                        }
                    }
                )
            )

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        languageBar
                        inputCard
                        if vm.state.isBusy {
                            translatingCard
                        }
                        if let message = vm.errorMessage {
                            errorCard(message)
                        }
                        if !vm.resultText.isEmpty {
                            resultCard
                                .id("result")
                        }
                        if !network.isConnected {
                            offlineCard
                        }
                        recentSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                    .pageWidthLimit()
                }
                .onChange(of: vm.resultText) { newValue in
                    if !newValue.isEmpty {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo("result", anchor: .top)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .sheet(isPresented: $showVoiceSheet) {
            VoiceInputSheet(language: vm.sourceLanguage) { text in
                vm.handleVoiceTranscript(text)
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showWritingTools) {
            WritingToolsView(initialText: vm.sourceText) { rewritten in
                vm.fill(rewritten)
                ToastCenter.shared.show("已写回输入框", icon: "wand.and.stars")
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showModelSelector) {
            ModelSelectorView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .fullScreenCover(isPresented: $showExpanded) {
            ExpandedTranslationView(
                sourceText: vm.sourceText,
                translatedText: vm.resultText,
                sourceLanguage: vm.sourceLanguage,
                targetLanguage: vm.resultLanguage ?? vm.targetLanguage,
                transliteration: vm.showTransliteration ? vm.transliteration : nil,
                recordID: vm.currentRecordID
            )
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: shareItems)
        }
        .confirmationDialog("更多操作", isPresented: $showMoreDialog, titleVisibility: .visible) {
            Button("复制原文") { UIPasteboard.general.string = vm.sourceText; ToastCenter.shared.show("已复制原文") }
            Button("导出 PDF") { exportPDF() }
            Button("清空输入与结果", role: .destructive) { showClearConfirm = true }
            Button("取消", role: .cancel) {}
        }
        .alert("清空当前内容？", isPresented: $showClearConfirm) {
            Button("清空", role: .destructive) { vm.clear() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("输入的文字与当前译文会被清空，历史记录不会受影响。")
        }
        .onAppear {
            if router.translateAutoStartVoice {
                router.translateAutoStartVoice = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    showVoiceSheet = true
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") { inputFocused = false }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.accent)
            }
        }
    }

    // MARK: - 语言栏

    private var languageBar: some View {
        HStack(spacing: 10) {
            languageButton(
                language: vm.sourceLanguage,
                caption: settings.sourceLanguage.isAuto ? "自动检测" : "源语言",
                showDetected: settings.sourceLanguage.isAuto
            ) {
                router.presentLanguagePicker(.source)
            }

            Button {
                vm.swapLanguages()
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(theme.accent)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(theme.cardBackground))
                    .overlay(Circle().stroke(theme.separator.opacity(0.5), lineWidth: 0.7))
            }
            .buttonStyle(PressableButtonStyle())

            languageButton(
                language: vm.targetLanguage,
                caption: "目标语言",
                showDetected: false
            ) {
                router.presentLanguagePicker(.target)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(theme.separator.opacity(0.45), lineWidth: 0.7)
        )
    }

    private func languageButton(language: AppLanguage, caption: String, showDetected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(language.flag).font(.system(size: 16))
                    Text(language.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                HStack(spacing: 4) {
                    Text(caption)
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                    if showDetected, vm.detectedLanguage != nil {
                        Circle().fill(theme.textTertiary).frame(width: 2.5, height: 2.5)
                        Text("已识别")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(theme.success)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(theme.cardBackground.opacity(0.75))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    // MARK: - 输入

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("原文")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.textTertiary)
                if !vm.resultText.isEmpty {
                    StatusBadge(text: vm.state.label, icon: "circle.fill")
                }
                Spacer()
                if !vm.sourceText.isEmpty {
                    Button("清空") {
                        vm.clear()
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(theme.textSecondary)
                }
            }

            ZStack(alignment: .topLeading) {
                if vm.sourceText.isEmpty {
                    Text("输入要翻译的文字，或点击下方麦克风说一句话…")
                        .font(.system(size: 17))
                        .foregroundColor(theme.textTertiary)
                        .padding(.top, 8)
                        .padding(.leading, 4)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $vm.sourceText)
                    .accessibilityIdentifier("translateInput")
                    .font(.system(size: 18))
                    .foregroundColor(theme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 128, maxHeight: 180)
                    .focused($inputFocused)
                    .textInputAutocapitalization(.sentences)
                    .autocorrectionDisabled(false)
                    .onChange(of: vm.sourceText) { value in
                        if value.count > 5000 {
                            vm.sourceText = String(value.prefix(5000))
                        }
                    }
            }

            HStack(spacing: 6) {
                Text("\(vm.sourceText.count) 字符")
                    .font(.system(size: 11))
                    .foregroundColor(theme.textTertiary)
                if vm.sourceText.count >= 1501 {
                    Text("· 长文本将自动分段")
                        .font(.system(size: 11))
                        .foregroundColor(theme.warning)
                }
                Spacer()
                actionChip(icon: "doc.on.clipboard", title: "粘贴", identifier: "pasteButton") {
                    vm.pasteFromClipboard()
                }
                actionChip(icon: "mic.fill", title: "说", tint: theme.color(.airActionOrange), identifier: "voiceInputButton") {
                    showVoiceSheet = true
                }
                actionChip(icon: "wand.and.stars", title: "改写", tint: theme.color(.airActionPurple), identifier: "writingToolsButton") {
                    showWritingTools = true
                }
            }
        }
        .cardStyle(cornerRadius: 24, padding: 16)
    }

    private func actionChip(icon: String, title: String, tint: Color? = nil, identifier: String = "", action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 11, weight: .semibold))
                Text(title).font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(tint ?? theme.textSecondary)
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(Capsule().fill(theme.fieldBackground))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityIdentifier(identifier)
    }

    // MARK: - 翻译中

    private var translatingCard: some View {
        HStack(spacing: 12) {
            LoadingPulse()
            VStack(alignment: .leading, spacing: 3) {
                Text(vm.state.label)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text("正在本地引擎中匹配最合适的表达…")
                    .font(.system(size: 11))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
        }
        .cardStyle(cornerRadius: 20)
    }

    // MARK: - 错误

    private func errorCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(theme.danger)
            VStack(alignment: .leading, spacing: 6) {
                Text(vm.state.label)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text(message)
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                    .lineSpacing(2)
                Button {
                    Task { await vm.translate() }
                } label: {
                    Text("重试")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.accent)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.danger.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.danger.opacity(0.2), lineWidth: 0.7)
        )
    }

    // MARK: - 结果

    private var resultCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(vm.resultLanguage?.flag ?? vm.targetLanguage.flag)
                    .font(.system(size: 18))
                Text(vm.resultLanguage?.name ?? vm.targetLanguage.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                StatusBadge(text: vm.provider.isEmpty ? "本地引擎" : vm.provider, icon: "cpu")
                Spacer()
                Button {
                    if SpeechSynthService.shared.isSpeaking {
                        vm.stopSpeaking()
                    } else {
                        vm.speakResult()
                    }
                } label: {
                    Image(systemName: SpeechSynthService.shared.isSpeaking ? "stop.fill" : "play.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(theme.accent.opacity(0.10)))
                }
                .buttonStyle(PressableButtonStyle())
                Button {
                    vm.toggleFavorite()
                } label: {
                    Image(systemName: vm.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(vm.isFavorite ? theme.warning : theme.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(theme.fieldBackground))
                }
                .buttonStyle(PressableButtonStyle())
            }

            Text(vm.resultText)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(theme.textPrimary)
                .lineSpacing(5)
                .textSelection(.enabled)

            if vm.showTransliteration {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "textformat.abc")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.color(.airActionPurple))
                        .padding(.top, 2)
                    Text(vm.transliteration)
                        .font(.system(size: 14))
                        .foregroundColor(theme.textSecondary)
                        .lineSpacing(3)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(theme.color(.airActionPurple).opacity(0.06))
                )
            }

            if let alternative = vm.alternativeText {
                Button {
                    vm.showAlternative()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                        Text("查看备选译法")
                        Spacer()
                        Text(alternative)
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                            .lineLimit(1)
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold))
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.color(.airActionPurple))
                    .padding(11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(theme.color(.airActionPurple).opacity(0.07))
                    )
                }
                .buttonStyle(PressableButtonStyle())
            }

            AIElementsDisclaimer()

            if vm.isContextLoading {
                contextLoading
            } else if !vm.contextItems.isEmpty {
                contextSection
            } else if vm.contextLimitReached {
                contextLimitCard
            }

            feedbackRow
            toolBar
        }
        .cardStyle(cornerRadius: 24, padding: 18)
        .sheet(isPresented: $vm.showingAlternative) {
            AlternativeSheet(
                alternative: vm.alternativeText ?? "",
                current: vm.resultText,
                onApply: { vm.applyAlternative() }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
    }

    private var contextLoading: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("语境信息")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                ProgressView().controlSize(.small)
            }
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 8)
                    .fill(theme.fieldBackground)
                    .frame(height: 34)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.elevatedBackground)
        )
    }

    private var contextSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("语境信息")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                StatusBadge(text: "AI 生成", icon: "sparkles", color: theme.color(.airActionPurple))
                Spacer()
                Button {
                    Task { await vm.retryContext() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.textSecondary)
                }
                .buttonStyle(.plain)
            }
            ForEach(vm.visibleContextItems) { item in
                contextItemView(item)
            }
            if !vm.extraContextItems.isEmpty {
                DisclosureGroup {
                    VStack(spacing: 8) {
                        ForEach(vm.extraContextItems) { item in
                            contextItemView(item)
                        }
                    }
                    .padding(.top, 6)
                } label: {
                    Text("展开全部语境（\(vm.extraContextItems.count)）")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.accent)
                }
                .tint(theme.accent)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.elevatedBackground)
        )
    }

    private func contextItemView(_ item: ContextInfoItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.section)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(theme.textTertiary)
            ForEach(Array(item.rows.prefix(6).enumerated()), id: \.offset) { _, row in
                HStack(alignment: .top, spacing: 8) {
                    ForEach(Array(row.enumerated()), id: \.offset) { columnIndex, value in
                        if !value.isEmpty {
                            Text(value)
                                .font(.system(size: 12, weight: columnIndex == 0 ? .semibold : .regular))
                                .foregroundColor(columnIndex == 0 ? theme.textPrimary : theme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .lineLimit(3)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(theme.cardBackground)
        )
    }

    private var contextLimitCard: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundColor(theme.color(.airActionPurple))
            VStack(alignment: .leading, spacing: 2) {
                Text("今日语境信息额度已用完")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text("升级会员，继续查看词典、同义词和例句。")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textSecondary)
            }
            Spacer()
            Button("升级") {
                router.presentUsagePaywall(.aiContext)
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(theme.accent)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.color(.airActionPurple).opacity(0.07))
        )
    }

    private var feedbackRow: some View {
        HStack(spacing: 14) {
            Text("这个译法有帮助吗？")
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
            Spacer()
            Button {
                vm.setFeedback(1)
            } label: {
                Image(systemName: vm.feedback == 1 ? "hand.thumbsup.fill" : "hand.thumbsup")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(vm.feedback == 1 ? theme.accent : theme.textTertiary)
            }
            .buttonStyle(.plain)
            Button {
                vm.setFeedback(-1)
            } label: {
                Image(systemName: vm.feedback == -1 ? "hand.thumbsdown.fill" : "hand.thumbsdown")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(vm.feedback == -1 ? theme.danger : theme.textTertiary)
            }
            .buttonStyle(.plain)
            Divider().frame(height: 16)
            Button {
                Task { await vm.regenerate() }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("换一种")
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.accent)
            }
            .buttonStyle(.plain)
        }
    }

    private var toolBar: some View {
        HStack(spacing: 0) {
            toolBarButton(icon: "doc.on.doc", title: "复制") {
                UIPasteboard.general.string = vm.resultText
                ToastCenter.shared.show("译文已复制")
            }
            toolBarButton(icon: "arrow.up.left.and.arrow.down.right", title: "展开") {
                showExpanded = true
            }
            toolBarButton(icon: "square.and.arrow.up", title: "分享") {
                shareItems = [vm.resultText]
                showShareSheet = true
            }
            toolBarButton(icon: vm.isFavorite ? "star.fill" : "star", title: vm.isFavorite ? "取消收藏" : "收藏") {
                vm.toggleFavorite()
            }
            toolBarButton(icon: SpeechSynthService.shared.isSpeaking ? "stop.fill" : "speaker.wave.2.fill", title: "朗读") {
                if SpeechSynthService.shared.isSpeaking { vm.stopSpeaking() } else { vm.speakResult() }
            }
            toolBarButton(icon: "ellipsis", title: "更多") {
                showMoreDialog = true
            }
        }
        .padding(.top, 2)
    }

    private func toolBarButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                Text(title)
                    .font(.system(size: 9))
            }
            .foregroundColor(theme.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 离线插卡

    private var offlineCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(theme.warning)
                .frame(width: 36, height: 36)
                .background(Circle().fill(theme.warning.opacity(0.12)))
            VStack(alignment: .leading, spacing: 3) {
                Text("离线翻译")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text(settings.downloadedLanguages.isEmpty
                     ? "正在准备离线词典。你可以继续使用应用，常用表达仍可翻译。"
                     : "已下载 \(settings.downloadedLanguages.count) 个离线语言包，断网时继续可用。")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textSecondary)
                    .lineSpacing(2)
            }
            Spacer()
            Toggle("", isOn: $settings.isOnDeviceTranslationEnabled)
                .labelsHidden()
                .tint(theme.accent)
                .scaleEffect(0.85)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.warning.opacity(0.08))
        )
    }

    // MARK: - 最近记录

    private var recentSection: some View {
        VStack(spacing: 10) {
            if !store.records.isEmpty {
                SectionTitle(title: "最近翻译", trailingText: "全部历史") {
                    router.open(.history)
                }
                VStack(spacing: 0) {
                    ForEach(Array(store.recent.prefix(3).enumerated()), id: \.element.id) { index, record in
                        Button {
                            router.openReading(recordID: record.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(record.languagePairTitle)
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(theme.accent)
                                    Spacer()
                                    Text(record.dateCreate, style: .time)
                                        .font(.system(size: 10))
                                        .foregroundColor(theme.textTertiary)
                                }
                                Text(record.sourceText)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                                    .lineLimit(1)
                                Text(record.targetText)
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.textSecondary)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)
                        if index < min(store.recent.count, 3) - 1 {
                            DividerLine()
                        }
                    }
                }
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
                )
            }
        }
    }

    // MARK: - 底部栏

    private var bottomBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    router.open(.camera)
                } label: {
                    bottomSmallButton(icon: "camera.fill", title: "拍照")
                }
                .buttonStyle(.plain)
                Button {
                    showVoiceSheet = true
                } label: {
                    bottomSmallButton(icon: "mic.fill", title: "语音")
                }
                .buttonStyle(.plain)
                Button {
                    vm.pasteFromClipboard()
                } label: {
                    bottomSmallButton(icon: "doc.on.clipboard", title: "粘贴")
                }
                .buttonStyle(.plain)
                Button {
                    showModelSelector = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: TranslationModels.model(id: settings.translationModel).icon)
                            .font(.system(size: 11, weight: .semibold))
                        Text(TranslationModels.model(id: settings.translationModel).title)
                            .font(.system(size: 11, weight: .semibold))
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 8, weight: .bold))
                    }
                    .foregroundColor(theme.accent)
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(Capsule().fill(theme.accent.opacity(0.10)))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }

            PrimaryActionButton(
                title: vm.state.isBusy ? "正在翻译…" : "翻译",
                icon: "character.bubble.fill",
                isLoading: vm.state.isBusy,
                enabled: !vm.sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ) {
                inputFocused = false
                Task { await vm.translate() }
            }
            .accessibilityIdentifier("translateButton")
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            DividerLine().opacity(0.6)
        }
        .accessibilityElement(children: .contain)
    }

    private func bottomSmallButton(icon: String, title: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
            Text(title).font(.system(size: 9))
        }
        .foregroundColor(theme.textSecondary)
        .frame(width: 52, height: 40)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.fieldBackground)
        )
    }

    private func exportPDF() {
        guard let record = vm.recordForCurrentResult() else {
            ToastCenter.shared.show("请先完成一次翻译", icon: "doc", color: .orange)
            return
        }
        do {
            let url = try PDFExporter.export(records: [record], title: "翻译结果")
            shareItems = [url]
            showShareSheet = true
        } catch {
            ToastCenter.shared.show(error.localizedDescription, icon: "exclamationmark.circle", color: .orange)
        }
    }
}

// MARK: - 免责声明

struct AIElementsDisclaimer: View {
    @ObservedObject private var theme = ThemeManager.shared
    var text: String = "AI 生成内容可能不准确，请核对结果。"

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "info.circle")
                .font(.system(size: 10, weight: .semibold))
            Text(text)
                .font(.system(size: 10))
        }
        .foregroundColor(theme.textTertiary)
    }
}

struct AlternativeSheet: View {
    @ObservedObject private var theme = ThemeManager.shared
    let alternative: String
    let current: String
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHandle()
            Text("备选译法")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            VStack(alignment: .leading, spacing: 6) {
                Text("当前译法")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(theme.textTertiary)
                Text(current)
                    .font(.system(size: 15))
                    .foregroundColor(theme.textSecondary)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("备选译法")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(theme.accent)
                Text(alternative)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(theme.textPrimary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.accent.opacity(0.08))
            )
            AIElementsDisclaimer()
            PrimaryActionButton(title: "使用这个译法", icon: "checkmark") {
                onApply()
                dismiss()
            }
            Spacer()
        }
        .padding(20)
        .background(AppBackground())
    }
}
