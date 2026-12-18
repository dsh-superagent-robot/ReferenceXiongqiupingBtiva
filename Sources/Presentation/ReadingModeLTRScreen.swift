// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct ReadingModeLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let recordIDLTR: UUID

    @State private var recordLTR: TranslationsLTRRecord?
    @State private var isLoadingLTR = true
    @State private var errorMessageLTR: String?
    @State private var showDeleteAlertLTR = false
    @State private var sharePayloadLTR: SharePayloadLTR?
    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            if isLoadingLTR {
                VStack { Spacer(); ProgressView("正在加载译文…"); Spacer() }
            } else if let recordLTR {
                ScrollView {
                    VStack(spacing: 14) {
                        textCardLTR(
                            labelLTR: recordLTR.recordLTRSourceName,
                            textLTR: recordLTR.recordLTRSourceText,
                            isSourceLTR: true
                        )
                        textCardLTR(
                            labelLTR: recordLTR.recordLTRTargetName,
                            textLTR: recordLTR.recordLTRTargetText,
                            isSourceLTR: false
                        )
                        if !recordLTR.recordLTRTransliteration.isEmpty {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "textformat.abc")
                                    .font(.system(size: 11))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR))
                                Text(recordLTR.recordLTRTransliteration)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                            .padding(.horizontal, 4)
                        }
                        if !recordLTR.recordLTRMeaning.isEmpty {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("含义")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                Text(recordLTR.recordLTRMeaning)
                                    .font(.system(size: 15))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(15)
                            .ltrGlassCard(cornerLTR: 18)
                        }
                        actionRowLTR(recordLTR)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
            } else {
                LTREmptyState(
                    symbolLTR: "text.book.closed",
                    titleLTR: "记录不存在",
                    messageLTR: "这条翻译可能已经被删除。"
                )
                Spacer()
            }
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .task { await loadLTR() }
        .confirmationDialog("删除这条记录？", isPresented: $showDeleteAlertLTR, titleVisibility: .visible) {
            Button("删除", role: .destructive) { deleteLTR() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后无法恢复。")
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .alert("提示", isPresented: Binding(
            get: { errorMessageLTR != nil },
            set: { if !$0 { errorMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessageLTR ?? "")
        }
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            Button {
                navigationLTR.popLTR()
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
                Text("阅读模式")
                    .font(.system(size: 21, weight: .bold))
                if let recordLTR {
                    Text("\(recordLTR.recordLTRSourceName) → \(recordLTR.recordLTRTargetName)")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let recordLTR {
                Button {
                    toggleFavoriteLTR(recordLTR)
                } label: {
                    Image(systemName: recordLTR.recordLTRIsFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(recordLTR.recordLTRIsFavorite ? themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR) : .secondary)
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(recordLTR.recordLTRIsFavorite ? "取消收藏" : "收藏")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private func textCardLTR(labelLTR: String, textLTR: String, isSourceLTR: Bool) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(labelLTR)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                Spacer()
                if isSourceLTR {
                    Text("原文")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.secondary)
                } else if let recordLTR {
                    Button {
                        if speechLTR.isSpeakingLTR {
                            speechLTR.stopLTR()
                        } else {
                            speechLTR.speakLTR(textLTRValue: recordLTR.recordLTRTargetText, languageCodeLTR: recordLTR.recordLTRTargetLanguageCode)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: speechLTR.isSpeakingLTR ? "stop.fill" : "play.fill")
                            Text(speechLTR.isSpeakingLTR ? "停止" : "朗读")
                        }
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(textLTR)
                .font(.system(size: isSourceLTR ? 17 : 21, weight: isSourceLTR ? .regular : .medium))
                .lineSpacing(5)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(17)
        .ltrGlassCard(cornerLTR: 22)
    }

    private func actionRowLTR(_ recordLTR: TranslationsLTRRecord) -> some View {
        HStack(spacing: 10) {
            actionButtonLTR("复制", "doc.on.doc") {
                UIPasteboard.general.string = recordLTR.recordLTRTargetText
            }
            actionButtonLTR("分享", "square.and.arrow.up") {
                shareLTR(recordLTR)
            }
            actionButtonLTR("导出 PDF", "arrow.down.doc") {
                exportPDFLTR(recordLTR)
            }
            actionButtonLTR("删除", "trash") {
                showDeleteAlertLTR = true
            }
        }
    }

    private func actionButtonLTR(_ titleLTR: String, _ symbolLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            VStack(spacing: 5) {
                Image(systemName: symbolLTR).font(.system(size: 16, weight: .medium))
                Text(titleLTR).font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .ltrGlassCard(cornerLTR: 15)
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func loadLTR() async {
        isLoadingLTR = true
        defer { isLoadingLTR = false }
        do {
            let snapshotLTR = try await appLTR.translationsFeatureLTR.loadLTROverview()
            recordLTR = snapshotLTR.snapshotLTRRecords.first { $0.id == recordIDLTR }
        } catch {
            errorMessageLTR = "无法读取这条记录"
        }
    }

    private func toggleFavoriteLTR(_ recordLTR: TranslationsLTRRecord) {
        Task {
            do {
                _ = try await appLTR.toggleFavoriteLTR(recordLTR.id)
                await loadLTR()
            } catch {
                await MainActor.run { errorMessageLTR = "收藏操作失败" }
            }
        }
    }

    private func deleteLTR() {
        Task {
            do {
                _ = try await appLTR.deleteLTRRecord(recordIDLTR)
                await MainActor.run { navigationLTR.popLTR() }
            } catch {
                await MainActor.run { errorMessageLTR = "删除失败，请重试" }
            }
        }
    }

    private func shareLTR(_ recordLTR: TranslationsLTRRecord) {
        let sourceNameLTR = recordLTR.recordLTRSourceLanguageCode.isEmpty ? recordLTR.recordLTRSourceName : recordLTR.recordLTRSourceName
        let targetNameLTR = recordLTR.recordLTRTargetLanguageCode.isEmpty ? recordLTR.recordLTRTargetName : recordLTR.recordLTRTargetName
        let textLTR = "\(recordLTR.recordLTRSourceText) \(recordLTR.recordLTRTargetText)\n\(sourceNameLTR)\n\(targetNameLTR)\n\n实时翻译"
        sharePayloadLTR = SharePayloadLTR(itemsLTR: [textLTR])
    }

    private func exportPDFLTR(_ recordLTR: TranslationsLTRRecord) {
        do {
            let urlLTR = try PDFLTRExporter.exportLTR(
                groupLTRValue: PDFTranslationGroupLTR(
                    languagePairTitleLTR: "\(recordLTR.recordLTRSourceName) → \(recordLTR.recordLTRTargetName)",
                    pdfTranslationsLTR: [recordLTR.recordLTRSourceText],
                    sourceTextLTR: [recordLTR.recordLTRSourceText],
                    targetTextLTR: [recordLTR.recordLTRTargetText]
                ),
                titleLTRValue: "实时翻译"
            )
            sharePayloadLTR = SharePayloadLTR(itemsLTR: [urlLTR])
        } catch {
            errorMessageLTR = "导出 PDF 失败"
        }
    }
}
