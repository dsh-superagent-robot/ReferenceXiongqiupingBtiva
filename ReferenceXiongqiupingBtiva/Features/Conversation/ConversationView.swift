import SwiftUI
import AVFoundation

enum ConversationSheet: String, Identifiable {
    case settings
    var id: String { rawValue }
}

struct ConversationTurn: Identifiable {
    let id = UUID()
    let original: String
    let translated: String
    let sourceLanguage: AppLanguage
    let targetLanguage: AppLanguage
    let isLeft: Bool
    let date: Date
}

struct ConversationView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var network = NetworkMonitor.shared
    @EnvironmentObject private var router: AppRouter

    @StateObject private var recognizer = SpeechRecognizer()
    @State private var turns: [ConversationTurn] = []
    @State private var isTranslating = false
    @State private var liveText = ""
    @State private var pulse = false
    @State private var showModeSelection = false
    @State private var activeSheet: ConversationSheet?
    @State private var showTextDemoInput = false
    @State private var demoText = ""
    @State private var showFeedback = false
    @State private var feedbackComment = ""
    @State private var lowVolume = false

    private var handsfree: Bool { settings.conversationMode == "handsfree" }
    private var sourceLanguage: AppLanguage { settings.sourceLanguage }
    private var targetLanguage: AppLanguage { settings.targetLanguage }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x07111F), Color(hex: 0x10233F)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: 0x007AFF).opacity(0.22))
                .frame(width: 380, height: 380)
                .blur(radius: 110)
                .offset(x: 150, y: -280)

            VStack(spacing: 0) {
                topBar
                languagePanels
                transcript
                recordingArea
            }

            if showModeSelection {
                modeSelectionOverlay
            }

            if showFeedback {
                feedbackOverlay
            }
        }
        .onAppear {
            pulse = true
            showModeSelection = !UserDefaults.standard.bool(forKey: "conversationModeChosen")
            lowVolume = AVAudioSession.sharedInstance().outputVolume < 0.2
        }
        .onDisappear {
            recognizer.stop()
            SpeechSynthService.shared.stop()
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .settings:
                conversationSettings
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
            }
        }
        .onChange(of: recognizer.transcript) { value in
            liveText = value
        }
    }

    // MARK: - 顶部

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                closeConversation()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Color.white.opacity(0.10)))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text("对话翻译")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .accessibilityIdentifier("pageTitle-对话翻译")
                Text(handsfree ? "免提模式 · 无需按住" : "手动模式 · 点按说话")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
            }
            Spacer()

            if lowVolume {
                Button {
                    ToastCenter.shared.show("请调高媒体音量", icon: "speaker.slash", color: .orange)
                } label: {
                    Image(systemName: "speaker.slash.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(hex: 0xFF9F0A))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color(hex: 0xFF9F0A).opacity(0.12)))
                }
                .buttonStyle(.plain)
            }

            Button {
                activeSheet = .settings
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.white.opacity(0.10)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
    }

    // MARK: - 语言

    private var languagePanels: some View {
        HStack(spacing: 10) {
            languagePanel(language: sourceLanguage, caption: "我说", alignment: .leading) {
                router.presentLanguagePicker(.source)
            }
            Button {
                settings.swapLanguages()
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(.plain)
            languagePanel(language: targetLanguage, caption: "翻译为", alignment: .trailing) {
                router.presentLanguagePicker(.target)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
    }

    private func languagePanel(language: AppLanguage, caption: String, alignment: HorizontalAlignment, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: alignment, spacing: 3) {
                Text(caption)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.45))
                HStack(spacing: 5) {
                    if alignment == .trailing { Spacer() }
                    Text(language.flag).font(.system(size: 16))
                    Text(language.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if alignment == .leading { Spacer() }
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 62)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 消息

    private var transcript: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    if turns.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right")
                                .font(.system(size: 30, weight: .medium))
                                .foregroundColor(.white.opacity(0.3))
                            Text("开始一段对话")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white.opacity(0.75))
                            Text(handsfree ? "点按麦克风，开始免提翻译。" : "点按麦克风开始，再点一次结束。")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(.top, 60)
                    }
                    ForEach(turns) { turn in
                        turnCard(turn)
                            .id(turn.id)
                    }
                    if recognizer.isRecording, !liveText.isEmpty {
                        liveCard
                            .id("live")
                    }
                    if isTranslating {
                        HStack(spacing: 8) {
                            LoadingPulse()
                            Text("正在翻译…")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(12)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
            .onChange(of: turns.count) { _ in
                withAnimation { proxy.scrollTo(turns.last?.id, anchor: .bottom) }
            }
            .onChange(of: liveText) { _ in
                withAnimation { proxy.scrollTo("live", anchor: .bottom) }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private func turnCard(_ turn: ConversationTurn) -> some View {
        HStack {
            if !turn.isLeft { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Text(turn.isLeft ? turn.sourceLanguage.name : turn.targetLanguage.name)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(.white.opacity(0.45))
                    Spacer()
                    Button {
                        SpeechSynthService.shared.speak(turn.translated, language: turn.targetLanguage)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
                Text(turn.original)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.55))
                    .lineLimit(4)
                Text(turn.translated)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white)
                    .lineSpacing(3)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(turn.isLeft ? Color.white.opacity(0.09) : Color(hex: 0x007AFF).opacity(0.24))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.07), lineWidth: 0.7)
            )
            if turn.isLeft { Spacer(minLength: 40) }
        }
    }

    private var liveCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("正在聆听…")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(Color(hex: 0x64D2FF))
                Text(liveText)
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(4)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.07))
            )
            Spacer(minLength: 40)
        }
    }

    // MARK: - 录音区

    private var recordingArea: some View {
        VStack(spacing: 12) {
            if !network.isConnected {
                Text("网络连接不可用，语音识别可能无法使用")
                    .font(.system(size: 10))
                    .foregroundColor(Color(hex: 0xFF9F0A))
            }

            Button {
                toggleRecording()
            } label: {
                ZStack {
                    if recognizer.isRecording {
                        Circle()
                            .stroke(Color(hex: 0x007AFF).opacity(0.35), lineWidth: 2)
                            .frame(width: 92, height: 92)
                            .scaleEffect(pulse ? 1.28 : 0.94)
                            .opacity(pulse ? 0.2 : 0.8)
                            .animation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true), value: pulse)
                    }
                    Circle()
                        .fill(recognizer.isRecording ? Color(hex: 0xFF453A) : Color(hex: 0x007AFF))
                        .frame(width: 72, height: 72)
                        .shadow(color: (recognizer.isRecording ? Color(hex: 0xFF453A) : Color(hex: 0x007AFF)).opacity(0.4), radius: 18, x: 0, y: 8)
                    Image(systemName: recognizer.isRecording ? "stop.fill" : "mic.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(PressableButtonStyle())

            Text(recognizer.isRecording ? "点按停止并翻译" : (handsfree ? "点按开始免提翻译" : "点按开始对话"))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.45))

            if showTextDemoInput {
                HStack(spacing: 8) {
                    TextField("输入一句话，模拟语音", text: $demoText)
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white.opacity(0.10))
                        )
                        .accessibilityIdentifier("conversationDemoField")
                    Button {
                        let text = demoText
                        showTextDemoInput = false
                        Task { await handleUtterance(text) }
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(Color(hex: 0x007AFF)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("conversationDemoTranslate")
                }
                .padding(.horizontal, 18)
            }

            HStack(spacing: 18) {
                Button {
                    showModeSelection = true
                } label: {
                    Label(handsfree ? "免提" : "手动", systemImage: handsfree ? "waveform" : "hand.tap")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.65))
                }
                .buttonStyle(.plain)

                Button {
                    demoText = ""
                    withAnimation(.easeInOut(duration: 0.2)) { showTextDemoInput.toggle() }
                } label: {
                    Label("文字演示", systemImage: "keyboard")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(showTextDemoInput ? Color(hex: 0x64D2FF) : .white.opacity(0.65))
                }
                .buttonStyle(.plain)

                Button {
                    if let last = turns.last {
                        SpeechSynthService.shared.speak(last.translated, language: last.targetLanguage)
                    }
                } label: {
                    Label("重播", systemImage: "gobackward")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.65))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 14)
        }
        .padding(.top, 8)
    }

    // MARK: - 模式选择

    private var modeSelectionOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("选择对话模式")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button {
                        showModeSelection = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
                modeOption(
                    title: "免提模式",
                    detail: "不用按住设备，直接开口说话，适合面对面对话。",
                    icon: "waveform",
                    selected: handsfree
                ) {
                    settings.conversationMode = "handsfree"
                    UserDefaults.standard.set(true, forKey: "conversationModeChosen")
                    showModeSelection = false
                }
                .accessibilityIdentifier("conversationMode-handsfree")
                modeOption(
                    title: "手动模式",
                    detail: "点按开始、再点结束，完全掌控对话节奏。",
                    icon: "hand.tap",
                    selected: !handsfree
                ) {
                    settings.conversationMode = "default"
                    UserDefaults.standard.set(true, forKey: "conversationModeChosen")
                    showModeSelection = false
                }
                .accessibilityIdentifier("conversationMode-manual")
                Text("可随时在对话页切换模式。")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color(hex: 0x15243A))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.white.opacity(0.09), lineWidth: 0.7)
            )
            .padding(.horizontal, 24)
        }
    }

    private func modeOption(title: String, detail: String, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(selected ? .white : Color(hex: 0x64D2FF))
                    .frame(width: 42, height: 42)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(selected ? Color(hex: 0x007AFF) : Color.white.opacity(0.08))
                    )
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(detail)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.5))
                        .lineSpacing(2)
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(hex: 0x64D2FF))
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(selected ? 0.10 : 0.04))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 设置与反馈

    private var conversationSettings: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHandle()
            Text("语音设置")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)
            HStack {
                Text("AI 语音")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Toggle("", isOn: $settings.isAiVoicesEnabled)
                    .labelsHidden()
                    .tint(theme.accent)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("语速")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                    Spacer()
                    Text("\(Int(settings.speechSpeed))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.accent)
                }
                Slider(value: $settings.speechSpeed, in: 0...100, step: 1)
                    .tint(theme.accent)
                Text("AI 语音开启时，语音与语速自定义不可用。")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
            }
            .opacity(settings.isAiVoicesEnabled ? 0.45 : 1)
            .disabled(settings.isAiVoicesEnabled)

            PrimaryActionButton(title: "知道了", icon: "checkmark") {
                activeSheet = nil
            }
            Spacer()
        }
        .padding(20)
        .background(AppBackground())
    }

    private var feedbackOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 30))
                    .foregroundColor(Color(hex: 0x64D2FF))
                Text("你喜欢这次对话吗？")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("请花一点时间评价这次体验")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
                HStack(spacing: 10) {
                    Button {
                        finishFeedback(positive: true)
                    } label: {
                        Text("喜欢")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(Capsule().fill(Color.white))
                    }
                    .buttonStyle(.plain)
                    Button {
                        finishFeedback(positive: false)
                    } label: {
                        Text("一般")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(Capsule().fill(Color.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }
                Button("关闭") {
                    showFeedback = false
                    router.open(.home)
                }
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
                .buttonStyle(.plain)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color(hex: 0x15243A))
            )
            .padding(.horizontal, 30)
        }
    }

    // MARK: - 逻辑

    private func toggleRecording() {
        if recognizer.isRecording {
            recognizer.stop()
            let text = recognizer.transcript
            liveText = ""
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ToastCenter.shared.show("没有识别到语音，请再试一次", icon: "mic.slash", color: .orange)
            } else {
                Task { await handleUtterance(text) }
            }
            return
        }
        guard network.isConnected else {
            ToastCenter.shared.show("网络连接不可用", icon: "wifi.slash", color: .orange)
            return
        }
        liveText = ""
        let language = sourceLanguage.isAuto ? LanguageCatalog.language(for: "en") : sourceLanguage
        Task {
            await recognizer.start(language: language)
        }
    }

    private func handleUtterance(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isTranslating = true
        defer { isTranslating = false }
        do {
            let output = try await LocalTranslationService.shared.translate(
                text: trimmed,
                source: sourceLanguage.isAuto ? LanguageCatalog.auto : sourceLanguage,
                target: targetLanguage
            )
            let turn = ConversationTurn(
                original: trimmed,
                translated: output.text,
                sourceLanguage: output.detectedSource,
                targetLanguage: targetLanguage,
                isLeft: turns.count % 2 == 0,
                date: Date()
            )
            turns.append(turn)
            if settings.soundEffects {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            SpeechSynthService.shared.speak(output.text, language: targetLanguage, speed: settings.speechSpeed)
            if handsfree {
                // 免提模式在朗读结束后自动继续聆听
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                    guard handsfree, !recognizer.isRecording, !isTranslating else { return }
                    toggleRecording()
                }
            }
        } catch {
            ToastCenter.shared.show((error as? LocalizedError)?.errorDescription ?? "翻译失败", icon: "exclamationmark.circle", color: .orange)
        }
    }

    private func closeConversation() {
        recognizer.stop()
        SpeechSynthService.shared.stop()
        let appeared = UserDefaults.standard.bool(forKey: "AirVoiceTrasnlation.feedbackAppeared")
        if !turns.isEmpty, !appeared {
            showFeedback = true
            UserDefaults.standard.set(true, forKey: "AirVoiceTrasnlation.feedbackAppeared")
        } else {
            router.open(.home)
        }
    }

    private func finishFeedback(positive: Bool) {
        showFeedback = false
        ToastCenter.shared.show(positive ? "感谢你的喜欢" : "感谢你的反馈", icon: "heart.fill", color: .pink)
        router.open(.home)
    }
}
