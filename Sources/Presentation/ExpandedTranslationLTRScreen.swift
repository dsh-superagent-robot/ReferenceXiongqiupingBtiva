// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct ExpandedTranslationLTRScreen: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let sourceTextLTR: String
    let resultLTR: TranslationLTRResult
    let sourceNameLTR: String
    let targetNameLTR: String

    @State private var sharePayloadLTR: SharePayloadLTR?
    @State private var toastMessageLTR: String?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.black.opacity(0.94), themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: .dark).opacity(0.75)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sourceNameLTR)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white.opacity(0.6))
                        Text(sourceTextLTR)
                            .font(.system(size: 16))
                            .foregroundStyle(.white.opacity(0.72))
                            .textSelection(.enabled)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(targetNameLTR)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white.opacity(0.6))
                        Text(resultLTR.resultLTRTranslatedText)
                            .font(.system(size: 30, weight: .medium))
                            .foregroundStyle(.white)
                            .lineSpacing(5)
                            .textSelection(.enabled)
                        if !resultLTR.resultLTRTransliteration.isEmpty {
                            Text(resultLTR.resultLTRTransliteration)
                                .font(.system(size: 15))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                    HStack(spacing: 12) {
                        Button {
                            UIPasteboard.general.string = resultLTR.resultLTRTranslatedText
                            toastMessageLTR = "译文已复制"
                        } label: {
                            Label("复制", systemImage: "doc.on.doc")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(.white.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        Button {
                            exportPDFLTR()
                        } label: {
                            Label("导出 PDF", systemImage: "square.and.arrow.up")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(.white.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Text("AI 生成内容可能不准确，请核对后再使用。")
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.45))
                }
                .padding(.horizontal, 22)
                .padding(.top, 76)
                .padding(.bottom, 50)
            }
            .scrollIndicators(.hidden)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                dismissLTR()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(.white, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
            .padding(.trailing, 18)
            .accessibilityLabel("关闭")
        }
        .overlay(alignment: .top) {
            if let toastMessageLTR {
                LTRHUDView(messageLTR: toastMessageLTR)
                    .padding(.top, 12)
                    .onAppear {
                        Task {
                            try? await Task.sleep(nanoseconds: 1_600_000_000)
                            withAnimation { self.toastMessageLTR = nil }
                        }
                    }
            }
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .statusBarHidden(false)
    }

    private func exportPDFLTR() {
        do {
            let urlLTR = try PDFLTRExporter.exportLTR(
                groupLTRValue: PDFTranslationGroupLTR(
                    languagePairTitleLTR: "\(sourceNameLTR) → \(targetNameLTR)",
                    pdfTranslationsLTR: [sourceTextLTR],
                    sourceTextLTR: [sourceTextLTR],
                    targetTextLTR: [resultLTR.resultLTRTranslatedText]
                ),
                titleLTRValue: "实时翻译"
            )
            sharePayloadLTR = SharePayloadLTR(itemsLTR: [urlLTR])
        } catch {
            toastMessageLTR = "导出 PDF 失败"
        }
    }
}
