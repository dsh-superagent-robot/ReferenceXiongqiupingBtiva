// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import SwiftUI

@MainActor
final class ChatLTRViewModel: ObservableObject {
    @Published var messagesLTR: [ChatLTRMessage] = []
    @Published var inputLTR = ""
    @Published var isStreamingLTR = false
    @Published var deepThinkingLTR = true
    @Published var followUpsLTR: [String] = []
    @Published var errorHUDLTR: String?
    @Published var showResetAlertLTR = false
    @Published var streamingMessageIDLTR: UUID?
    @Published var usedFollowUpsLTR: Set<String> = []

    private var chatFeatureLTR: ChatLTRFeature?
    private var membershipLTR: MembershipLTRStore?
    private var streamTaskLTR: Task<Void, Never>?

    let initialSuggestionsLTR = [
        "帮我把“今天天气真好”翻译成英语",
        "用简单的话解释一下人工智能",
        "帮我写一封简短的英文邮件",
        "这句话的语法正确吗？"
    ]

    func configureLTR(chatFeatureLTR: ChatLTRFeature, membershipLTR: MembershipLTRStore) {
        self.chatFeatureLTR = chatFeatureLTR
        self.membershipLTR = membershipLTR
    }

    var canSendLTR: Bool {
        !inputLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isStreamingLTR
    }

    func sendInputLTR() {
        let textLTR = inputLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textLTR.isEmpty else { return }
        guard !isStreamingLTR else { return }
        guard let membershipLTR else { return }
        membershipLTR.requestAccessLTR(featureLTRValue: .chatLTR, sourceLTRValue: "chat") { [weak self] in
            guard let self else { return }
            self.inputLTR = ""
            self.followUpsLTR = []
            self.messagesLTR.append(ChatLTRMessage(roleLTRValue: .userLTR, contentLTRValue: textLTR))
            self.startStreamLTR()
        }
    }

    func sendFollowUpLTR(_ textLTR: String) {
        guard !isStreamingLTR else { return }
        guard let membershipLTR else { return }
        membershipLTR.requestAccessLTR(featureLTRValue: .chatLTR, sourceLTRValue: "chat") { [weak self] in
            guard let self else { return }
            self.usedFollowUpsLTR.insert(textLTR)
            self.followUpsLTR = []
            self.messagesLTR.append(ChatLTRMessage(roleLTRValue: .userLTR, contentLTRValue: textLTR))
            self.startStreamLTR()
        }
    }

    func retryLTR(_ messageIDLTR: UUID) {
        guard !isStreamingLTR, let chatFeatureLTR else { return }
        guard let indexLTR = messagesLTR.firstIndex(where: { $0.id == messageIDLTR }) else { return }
        if indexLTR > 0 {
            messagesLTR.removeSubrange(indexLTR...)
            if messagesLTR.last?.messageLTRRole != .userLTR {
                return
            }
            startStreamLTR()
        } else {
            _ = chatFeatureLTR
        }
    }

    private func startStreamLTR() {
        guard let chatFeatureLTR else { return }
        let historyLTR = messagesLTR.filter {
            $0.messageLTRState == .messageLTR && $0.messageLTRRole != .systemLTR
        }
        guard historyLTR.last?.messageLTRRole == .userLTR else { return }
        let assistantLTR = ChatLTRMessage(roleLTRValue: .assistantLTR, contentLTRValue: "", stateLTRValue: .loadingLTR)
        messagesLTR.append(assistantLTR)
        let assistantIDLTR = assistantLTR.id
        streamingMessageIDLTR = assistantIDLTR
        isStreamingLTR = true
        errorHUDLTR = nil
        let deepLTR = deepThinkingLTR
        streamTaskLTR?.cancel()
        streamTaskLTR = Task { [weak self] in
            do {
                let finalLTR = try await chatFeatureLTR.streamLTRReply(
                    messagesLTRValue: historyLTR,
                    deepThinkingLTR: deepLTR
                ) { [weak self] deltaLTR in
                    await self?.applyDeltaLTR(deltaLTR, toLTR: assistantIDLTR)
                }
                await self?.finishStreamLTR(finalLTR, toLTR: assistantIDLTR)
            } catch {
                await self?.failStreamLTR(error, toLTR: assistantIDLTR)
            }
        }
    }

    private func applyDeltaLTR(_ deltaLTR: ChatLTRDelta, toLTR idLTR: UUID) {
        guard let indexLTR = messagesLTR.firstIndex(where: { $0.id == idLTR }) else { return }
        messagesLTR[indexLTR].messageLTRContent += deltaLTR.deltaLTRContent
        messagesLTR[indexLTR].messageLTRReasoning += deltaLTR.deltaLTRReasoning
    }

    private func finishStreamLTR(_ finalLTR: String, toLTR idLTR: UUID) {
        guard let indexLTR = messagesLTR.firstIndex(where: { $0.id == idLTR }) else { return }
        let contentLTR = finalLTR.isEmpty ? messagesLTR[indexLTR].messageLTRContent : finalLTR
        messagesLTR[indexLTR].messageLTRContent = contentLTR
        messagesLTR[indexLTR].messageLTRState = .messageLTR
        messagesLTR[indexLTR].messageLTRError = nil
        isStreamingLTR = false
        streamingMessageIDLTR = nil
        if let chatFeatureLTR {
            Task { [weak self] in
                let suggestionsLTR = await chatFeatureLTR.followUpsLTR(forLTRText: contentLTR)
                await MainActor.run {
                    guard let self else { return }
                    let filteredLTR = suggestionsLTR.filter { !self.usedFollowUpsLTR.contains($0) }
                    self.followUpsLTR = filteredLTR.isEmpty ? suggestionsLTR : filteredLTR
                }
            }
        }
    }

    private func failStreamLTR(_ error: Error, toLTR idLTR: UUID) {
        guard let indexLTR = messagesLTR.firstIndex(where: { $0.id == idLTR }) else { return }
        let messageLTR = chatFailureMessageLTR(error)
        messagesLTR[indexLTR].messageLTRState = .errorLTR
        messagesLTR[indexLTR].messageLTRError = messageLTR
        isStreamingLTR = false
        streamingMessageIDLTR = nil
        errorHUDLTR = messageLTR
    }

    private func chatFailureMessageLTR(_ error: Error) -> String {
        if let urlErrorLTR = error as? URLError {
            switch urlErrorLTR.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut:
                return "我无法连接网络，请检查网络连接后重试。"
            default:
                return "出了点问题，需要我重试吗？"
            }
        }
        if let appErrorLTR = error as? AppLTRError {
            switch appErrorLTR {
            case .networkLTRUnavailable:
                return "我无法连接网络，请检查网络连接后重试。"
            case .parseLTRFailure:
                return "回答解析失败，请重试。"
            case .timeoutLTRRequest:
                return "回答超时，需要我重试吗？"
            default:
                return "出了点问题，需要我重试吗？"
            }
        }
        return "出了点问题，需要我重试吗？"
    }

    func stopStreamLTR() {
        streamTaskLTR?.cancel()
        streamTaskLTR = nil
        if let streamingMessageIDLTR, let indexLTR = messagesLTR.firstIndex(where: { $0.id == streamingMessageIDLTR }) {
            if messagesLTR[indexLTR].messageLTRContent.isEmpty {
                messagesLTR[indexLTR].messageLTRState = .errorLTR
                messagesLTR[indexLTR].messageLTRError = "已停止生成"
            } else {
                messagesLTR[indexLTR].messageLTRState = .messageLTR
            }
        }
        isStreamingLTR = false
        self.streamingMessageIDLTR = nil
    }

    func resetLTR() {
        streamTaskLTR?.cancel()
        messagesLTR = []
        inputLTR = ""
        followUpsLTR = []
        isStreamingLTR = false
        streamingMessageIDLTR = nil
        errorHUDLTR = nil
        usedFollowUpsLTR = []
    }

    func setLikeLTR(_ idLTR: UUID, likedLTR: Bool?) {
        guard let indexLTR = messagesLTR.firstIndex(where: { $0.id == idLTR }) else { return }
        messagesLTR[indexLTR].messageLTRIsLiked = likedLTR
    }
}

struct ChatLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @StateObject private var viewModelLTR = ChatLTRViewModel()
    @State private var sharePayloadLTR: SharePayloadLTR?
    @FocusState private var inputFocusedLTR: Bool

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            ScrollViewReader { proxyLTR in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        if viewModelLTR.messagesLTR.isEmpty {
                            emptyStateLTR
                        }
                        ForEach(viewModelLTR.messagesLTR) { messageLTR in
                            messageRowLTR(messageLTR)
                                .id(messageLTR.id)
                        }
                        if !viewModelLTR.followUpsLTR.isEmpty {
                            followUpRowLTR
                        }
                        Color.clear.frame(height: 8).id("chatBottomLTR")
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                }
                .scrollIndicators(.hidden)
                .onChange(of: viewModelLTR.messagesLTR) { _ in
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxyLTR.scrollTo("chatBottomLTR", anchor: .bottom)
                    }
                }
            }
            inputBarLTR
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModelLTR.configureLTR(chatFeatureLTR: appLTR.chatFeatureLTR, membershipLTR: membershipLTR)
            #if DEBUG
            let argumentsLTR = ProcessInfo.processInfo.arguments
            if let indexLTR = argumentsLTR.firstIndex(of: "-ltrChatPrefill"), indexLTR + 1 < argumentsLTR.count {
                viewModelLTR.inputLTR = argumentsLTR[indexLTR + 1]
                if argumentsLTR.contains("-ltrAutoSend") {
                    Task {
                        try? await Task.sleep(nanoseconds: 500_000_000)
                        await MainActor.run { viewModelLTR.sendInputLTR() }
                    }
                }
            }
            #endif
        }
        .alert("重置对话？", isPresented: $viewModelLTR.showResetAlertLTR) {
            Button("重置", role: .destructive) { viewModelLTR.resetLTR() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("当前对话记录将被清空，且无法恢复。")
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .overlay(alignment: .top) {
            if let errorHUDLTR = viewModelLTR.errorHUDLTR {
                LTRHUDView(messageLTR: errorHUDLTR)
                    .padding(.top, 8)
                    .onTapGesture { viewModelLTR.errorHUDLTR = nil }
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
                Text("AI 对话")
                    .font(.system(size: 21, weight: .bold))
                Text(membershipLTR.isProLTR ? "会员无限对话" : "今日剩余 \(membershipLTR.remainingLTR(.chatLTR)) 次")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                viewModelLTR.showResetAlertLTR = true
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("重置对话")
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 6)
    }

    private var emptyStateLTR: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR),
                                themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text("🐼").font(.system(size: 34))
            }
            .frame(width: 78, height: 78)
            Text("我能帮你做什么？")
                .font(.system(size: 22, weight: .bold))
            Text("提问、翻译、润色，或者只是聊聊天")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            VStack(spacing: 8) {
                ForEach(viewModelLTR.initialSuggestionsLTR, id: \.self) { suggestionLTR in
                    Button {
                        viewModelLTR.inputLTR = suggestionLTR
                        inputFocusedLTR = true
                    } label: {
                        HStack {
                            Text(suggestionLTR)
                                .font(.system(size: 13))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "plus.circle")
                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 11)
                        .ltrGlassCard(cornerLTR: 15)
                        .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 20)
        .padding(.bottom, 10)
    }

    @ViewBuilder
    private func messageRowLTR(_ messageLTR: ChatLTRMessage) -> some View {
        if messageLTR.messageLTRRole == .userLTR {
            HStack {
                Spacer(minLength: 44)
                Text(messageLTR.messageLTRContent)
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            colors: [
                                themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                                themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                    .textSelection(.enabled)
            }
        } else {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 9) {
                    ZStack {
                        Circle().fill(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.16))
                        Text("🐼").font(.system(size: 18))
                    }
                    .frame(width: 34, height: 34)
                    VStack(alignment: .leading, spacing: 7) {
                        if messageLTR.messageLTRState == .loadingLTR && messageLTR.messageLTRContent.isEmpty {
                            HStack(spacing: 5) {
                                ProgressView().scaleEffect(0.7)
                                Text("正在思考…").font(.system(size: 12)).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        } else {
                            if viewModelLTR.deepThinkingLTR && !messageLTR.messageLTRReasoning.isEmpty {
                                reasoningViewLTR(messageLTR)
                            }
                            if !messageLTR.messageLTRContent.isEmpty {
                                MarkdownTextLTR(contentLTR: messageLTR.messageLTRContent)
                            }
                            if messageLTR.messageLTRState == .loadingLTR {
                                ProgressView().scaleEffect(0.65)
                            }
                        }
                        if messageLTR.messageLTRState == .errorLTR {
                            Text(messageLTR.messageLTRError ?? "出了点问题，需要我重试吗？")
                                .font(.system(size: 13))
                                .foregroundStyle(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR))
                            Button {
                                viewModelLTR.retryLTR(messageLTR.id)
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.clockwise")
                                    Text("重试")
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .ltrGlassCard(cornerLTR: 17)
                    Spacer(minLength: 30)
                }
                if messageLTR.messageLTRState == .messageLTR {
                    actionRowLTR(messageLTR)
                }
            }
        }
    }

    private func reasoningViewLTR(_ messageLTR: ChatLTRMessage) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("思考过程")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
            Text(messageLTR.messageLTRReasoning)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(8)
        }
        .padding(9)
        .background(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func actionRowLTR(_ messageLTR: ChatLTRMessage) -> some View {
        HStack(spacing: 15) {
            chatActionLTR("doc.on.doc") {
                UIPasteboard.general.string = messageLTR.messageLTRContent
            }
            chatActionLTR("square.and.arrow.up") {
                sharePayloadLTR = SharePayloadLTR(itemsLTR: [messageLTR.messageLTRContent])
            }
            chatActionLTR("speaker.wave.2") {
                let languageCodeLTR = LanguageLTRCatalog.detectLTR(messageLTR.messageLTRContent)?.langLTRCode ?? "zh"
                SpeechSynthesizerLTR.sharedLTR.speakLTR(textLTRValue: messageLTR.messageLTRContent, languageCodeLTR: languageCodeLTR)
            }
            chatActionLTR("hand.thumbsup" + (messageLTR.messageLTRIsLiked == true ? ".fill" : "")) {
                viewModelLTR.setLikeLTR(messageLTR.id, likedLTR: messageLTR.messageLTRIsLiked == true ? nil : true)
            }
            chatActionLTR("hand.thumbsdown" + (messageLTR.messageLTRIsLiked == false ? ".fill" : "")) {
                viewModelLTR.setLikeLTR(messageLTR.id, likedLTR: messageLTR.messageLTRIsLiked == false ? nil : false)
            }
            chatActionLTR("arrow.clockwise") {
                viewModelLTR.retryLTR(messageLTR.id)
            }
        }
        .padding(.leading, 44)
    }

    private func chatActionLTR(_ symbolLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            Image(systemName: symbolLTR)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var followUpRowLTR: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("继续追问")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.leading, 44)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModelLTR.followUpsLTR, id: \.self) { followUpLTR in
                        Button {
                            viewModelLTR.sendFollowUpLTR(followUpLTR)
                        } label: {
                            Text(followUpLTR)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, 44)
            }
        }
    }

    private var inputBarLTR: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Button {
                    viewModelLTR.deepThinkingLTR.toggle()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "brain.head.profile")
                        Text("深度思考")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(viewModelLTR.deepThinkingLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(
                        Capsule().fill(viewModelLTR.deepThinkingLTR ? themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR))
                    )
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                Spacer()
                if viewModelLTR.isStreamingLTR {
                    Button("停止") {
                        viewModelLTR.stopStreamLTR()
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR))
                }
            }
            HStack(alignment: .bottom, spacing: 9) {
                TextField("输入你的问题…", text: $viewModelLTR.inputLTR, axis: .vertical)
                    .lineLimit(1...5)
                    .font(.system(size: 15))
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .focused($inputFocusedLTR)
                    .disabled(viewModelLTR.isStreamingLTR)
                Button {
                    viewModelLTR.sendInputLTR()
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(
                            Circle().fill(viewModelLTR.canSendLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrLabelSecondary, schemeLTRValue: colorSchemeLTR))
                        )
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(!viewModelLTR.canSendLTR)
                .accessibilityLabel("发送")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.45)).frame(height: 0.5)
        }
    }
}

struct MarkdownTextLTR: View {
    let contentLTR: String

    var body: some View {
        Group {
            if let attributedLTR = try? AttributedString(
                markdown: contentLTR,
                options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
            ) {
                Text(attributedLTR)
            } else {
                Text(contentLTR)
            }
        }
        .font(.system(size: 15))
        .lineSpacing(4)
        .textSelection(.enabled)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
