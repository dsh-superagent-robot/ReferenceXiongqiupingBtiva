// Architecture: MicrokernelModules
// Layer: Application

import Foundation

actor ChatLTRFeature: ChatLTRAPI {
    nonisolated let featureLTRIdentifier = "chat"
    nonisolated let featureLTRTitle = "AI 对话"
    nonisolated let featureLTRSummary = "随时提问，获得流式回答与追问建议"
    nonisolated let featureLTRSymbol = "bubble.left.and.bubble.right.fill"
    nonisolated let featureLTRGroup = "智能能力"

    private let aiLTRService: AIServiceLTR

    init(aiLTRService: AIServiceLTR = AIServiceLTR()) {
        self.aiLTRService = aiLTRService
    }

    func streamLTRReply(
        messagesLTRValue: [ChatLTRMessage],
        deepThinkingLTR: Bool,
        onDeltaLTR: @Sendable (ChatLTRDelta) async -> Void
    ) async throws -> String {
        let payloadLTRValue: [ChatLTRPayloadMessage] = messagesLTRValue
            .filter { messageLTRValue in
                messageLTRValue.messageLTRState == .messageLTR
                    && !messageLTRValue.messageLTRContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    && messageLTRValue.messageLTRRole != .systemLTR
            }
            .suffix(20)
            .map { messageLTRValue in
                ChatLTRPayloadMessage(
                    role: messageLTRValue.messageLTRRole == .userLTR ? "user" : "assistant",
                    content: messageLTRValue.messageLTRContent
                )
            }
        guard let lastMessageLTR = payloadLTRValue.last, lastMessageLTR.role == "user" else {
            throw AppLTRError.invalidLTRInput
        }
        return try await aiLTRService.streamChatLTR(
            messagesLTRValue: payloadLTRValue,
            deepThinkingLTR: deepThinkingLTR,
            onDeltaLTR: onDeltaLTR
        )
    }

    func followUpsLTR(forLTRText: String) async -> [String] {
        await aiLTRService.followUpsLTR(forLTRText: forLTRText)
    }

    func resetLTRConversation() async {}
}
