// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct WritingToolsLTRSheet: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let initialTextLTR: String
    let onApplyLTR: (String) -> Void

    @State private var inputTextLTR: String
    @State private var selectedOptionLTR: WritingLTROption = .keepOriginalLTR
    @State private var resultTextLTR = ""
    @State private var isGeneratingLTR = false
    @State private var errorMessageLTR: String?
    @State private var outputsLTR: [String] = []
    @State private var outputIndexLTR = -1
    @State private var showHUDLTR = false
    @FocusState private var focusedLTR: Bool

    init(initialTextLTR: String, onApplyLTR: @escaping (String) -> Void) {
        self.initialTextLTR = initialTextLTR
        self.onApplyLTR = onApplyLTR
        _inputTextLTR = State(initialValue: initialTextLTR)
    }

    private var wordsLTR: [String] {
        inputTextLTR.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    inputSectionLTR
                    optionsSectionLTR
                    generateButtonLTR
                    if !resultTextLTR.isEmpty {
                        resultSectionLTR
                    }
                    if let errorMessageLTR {
                        LTRInlineError(messageLTR: errorMessageLTR)
                        if !membershipLTR.isProLTR {
                            LTRSecondaryButton(titleLTR: "开通会员，无限改写", symbolLTR: "crown.fill") {
                                dismissLTR()
                                Task {
                                    try? await Task.sleep(nanoseconds: 350_000_000)
                                    membershipLTR.presentPaywallLTR(sourceLTRValue: "writing")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .background(LTRBackgroundView())
        .overlay(alignment: .top) {
            if showHUDLTR {
                LTRHUDView(messageLTR: "至少输入 2 个词才能改写")
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .task {
            if inputTextLTR.isEmpty {
                inputTextLTR = initialTextLTR
            }
        }
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            Button {
                dismissLTR()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭")
            VStack(alignment: .leading, spacing: 1) {
                Text("AI 写作工具")
                    .font(.system(size: 21, weight: .bold))
                Text("调整语气、长度，或修正语法")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    private var inputSectionLTR: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("待改写内容")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(wordsLTR.count) 个词")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            TextEditor(text: $inputTextLTR)
                .font(.system(size: 16))
                .frame(minHeight: 120, maxHeight: 190)
                .scrollContentBackground(.hidden)
                .padding(10)
                .ltrGlassCard(cornerLTR: 16)
                .focused($focusedLTR)
        }
    }

    private var optionsSectionLTR: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("改写方式")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            ForEach(["语法", "语气", "长度"], id: \.self) { groupLTR in
                VStack(alignment: .leading, spacing: 6) {
                    Text(groupLTR)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(WritingLTROption.allCases.filter { $0.optionLTRGroup == groupLTR }) { optionLTR in
                                Button {
                                    selectedOptionLTR = optionLTR
                                } label: {
                                    Text(optionLTR.optionLTRTitle)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(selectedOptionLTR == optionLTR ? .white : themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(
                                            Capsule().fill(selectedOptionLTR == optionLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR))
                                        )
                                        .contentShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
    }

    private var generateButtonLTR: some View {
        LTRPrimaryButton(
            titleLTR: isGeneratingLTR ? "正在生成…" : "生成改写",
            symbolLTR: "wand.and.stars",
            isLoadingLTR: isGeneratingLTR,
            isEnabledLTR: !isGeneratingLTR,
            actionLTR: { generateLTR(isRegenerateLTR: false) }
        )
    }

    private var resultSectionLTR: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("改写结果")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Button {
                    UIPasteboard.general.string = resultTextLTR
                } label: {
                    Label("复制", systemImage: "doc.on.doc")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            }
            Text(resultTextLTR)
                .font(.system(size: 16))
                .lineSpacing(4)
                .textSelection(.enabled)
                .padding(13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            HStack(spacing: 10) {
                actionChipLTR("撤销", "arrow.uturn.backward") { undoOutputLTR() }
                    .disabled(outputIndexLTR <= 0)
                actionChipLTR("重做", "arrow.uturn.forward") { redoOutputLTR() }
                    .disabled(outputIndexLTR >= outputsLTR.count - 1)
                actionChipLTR("重试", "arrow.clockwise") { generateLTR(isRegenerateLTR: false) }
                actionChipLTR("再生成", "sparkles") { generateLTR(isRegenerateLTR: true) }
                actionChipLTR("纠错", "checkmark.seal") {
                    selectedOptionLTR = .fixGrammarLTR
                    generateLTR(isRegenerateLTR: false)
                }
            }

            LTRPrimaryButton(titleLTR: "写回输入框", symbolLTR: "arrow.down.to.line", actionLTR: {
                onApplyLTR(resultTextLTR)
                dismissLTR()
            })
        }
    }

    private func actionChipLTR(_ titleLTR: String, _ symbolLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            VStack(spacing: 3) {
                Image(systemName: symbolLTR).font(.system(size: 13, weight: .medium))
                Text(titleLTR).font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func generateLTR(isRegenerateLTR: Bool) {
        focusedLTR = false
        guard wordsLTR.count >= 2 else {
            withAnimation { showHUDLTR = true }
            Task {
                try? await Task.sleep(nanoseconds: 1_800_000_000)
                withAnimation { showHUDLTR = false }
            }
            return
        }
        guard !isGeneratingLTR else { return }
        guard membershipLTR.consumeLTR(.writingLTR) else {
            errorMessageLTR = "今日免费改写次数已用完，开通会员后可无限使用。"
            return
        }
        errorMessageLTR = nil
        isGeneratingLTR = true
        let previousLTR = isRegenerateLTR ? resultTextLTR : outputsLTR.last
        Task {
            do {
                let valueLTR = try await appLTR.translationsFeatureLTR.writingLTR(
                    inputLTRText: inputTextLTR,
                    optionLTRValue: selectedOptionLTR,
                    previousLTRText: previousLTR
                )
                await MainActor.run {
                    resultTextLTR = valueLTR
                    if outputIndexLTR < outputsLTR.count - 1 {
                        outputsLTR = Array(outputsLTR.prefix(outputIndexLTR + 1))
                    }
                    outputsLTR.append(valueLTR)
                    outputIndexLTR = outputsLTR.count - 1
                    isGeneratingLTR = false
                }
            } catch {
                await MainActor.run {
                    isGeneratingLTR = false
                    errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "改写失败，请稍后重试"
                }
            }
        }
    }

    private func undoOutputLTR() {
        guard outputIndexLTR > 0 else { return }
        outputIndexLTR -= 1
        resultTextLTR = outputsLTR[outputIndexLTR]
    }

    private func redoOutputLTR() {
        guard outputIndexLTR < outputsLTR.count - 1 else { return }
        outputIndexLTR += 1
        resultTextLTR = outputsLTR[outputIndexLTR]
    }
}
