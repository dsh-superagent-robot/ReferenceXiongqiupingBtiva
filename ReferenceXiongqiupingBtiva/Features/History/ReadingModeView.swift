import SwiftUI
import UIKit

struct ReadingModeView: View {
    let recordID: String

    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var store = TranslationStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var showDeleteConfirm = false
    @State private var showOriginalAll = false

    private var record: TranslationRecord? { store.record(id: recordID) }

    var body: some View {
        ZStack {
            AppBackground()
            if let record {
                VStack(spacing: 0) {
                    topBar(record)
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            sourceSection(record)
                            translationSection(record)
                            if let transliteration = record.transliteration, !transliteration.isEmpty {
                                transliterationSection(transliteration)
                            }
                            if let meaning = record.meaning, !meaning.isEmpty {
                                meaningSection(meaning)
                            }
                            if !record.contextItems.isEmpty {
                                contextSection(record)
                            }
                            if record.contextItems.isEmpty {
                                AIElementsDisclaimer()
                                    .padding(.top, 4)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 14)
                        .padding(.bottom, 40)
                        .frame(maxWidth: 760)
                        .frame(maxWidth: .infinity)
                    }
                }
            } else {
                EmptyStateView(icon: "doc.text.magnifyingglass", title: "这条记录已不存在", message: "它可能已被删除。") {
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
        .alert("删除这条翻译？", isPresented: $showDeleteConfirm) {
            Button("删除", role: .destructive) {
                store.delete(recordID)
                dismiss()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后无法恢复。")
        }
    }

    private func topBar(_ record: TranslationRecord) -> some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.backward")
                    Text("返回")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(theme.textSecondary)
            }
            .buttonStyle(.plain)
            Spacer()
            Text("阅读模式")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            Spacer()
            Menu {
                Button {
                    UIPasteboard.general.string = record.sourceText + "\n" + record.targetText
                    ToastCenter.shared.show("已复制原文与译文")
                } label: {
                    Label("复制", systemImage: "doc.on.doc")
                }
                Button {
                    shareText(record)
                } label: {
                    Label("分享", systemImage: "square.and.arrow.up")
                }
                Button {
                    store.toggleFavorite(record.id)
                } label: {
                    Label(record.isFavorite ? "取消收藏" : "收藏", systemImage: record.isFavorite ? "star.slash" : "star")
                }
                Button {
                    exportPDF(record)
                } label: {
                    Label("导出 PDF", systemImage: "doc.richtext")
                }
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("删除", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(theme.fieldBackground))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    private func sourceSection(_ record: TranslationRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(record.sourceLanguageName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(theme.textTertiary)
                Spacer()
                Text(record.source.displayName)
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
                Text(record.dateCreate, style: .date)
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
            }
            let previewLimit = 100
            let text = record.sourceText.count > previewLimit && !showOriginalAll
                ? String(record.sourceText.prefix(previewLimit)) + "…"
                : record.sourceText
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(5)
                .textSelection(.enabled)
            if record.sourceText.count > previewLimit {
                Button(showOriginalAll ? "收起原文" : "展开完整原文") {
                    withAnimation(.easeInOut(duration: 0.2)) { showOriginalAll.toggle() }
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(theme.accent)
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
        )
    }

    private func translationSection(_ record: TranslationRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text(record.targetLanguageName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.accent)
                StatusBadge(text: record.provider, icon: "cpu")
                Spacer()
                Button {
                    SpeechSynthService.shared.speak(record.targetText, language: LanguageCatalog.language(for: record.targetLanguageCode))
                } label: {
                    Image(systemName: SpeechSynthService.shared.isSpeaking ? "stop.fill" : "play.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(theme.accent.opacity(0.10)))
                }
                .buttonStyle(.plain)
                Button {
                    store.toggleFavorite(record.id)
                    ToastCenter.shared.show(record.isFavorite ? "已取消收藏" : "已加入收藏", icon: record.isFavorite ? "star" : "star.fill")
                } label: {
                    Image(systemName: record.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(record.isFavorite ? theme.warning : theme.textSecondary)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(theme.fieldBackground))
                }
                .buttonStyle(.plain)
            }
            Text(record.targetText)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(theme.textPrimary)
                .lineSpacing(6)
                .textSelection(.enabled)
            HStack(spacing: 18) {
                readingAction(icon: "doc.on.doc", title: "复制") {
                    UIPasteboard.general.string = record.targetText
                    ToastCenter.shared.show("译文已复制")
                }
                readingAction(icon: "square.and.arrow.up", title: "分享") {
                    shareText(record)
                }
                readingAction(icon: record.isFavorite ? "star.fill" : "star", title: record.isFavorite ? "取消收藏" : "收藏") {
                    store.toggleFavorite(record.id)
                }
                readingAction(icon: "trash", title: "删除", tint: theme.danger) {
                    showDeleteConfirm = true
                }
            }
            .padding(.top, 4)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
        )
    }

    private func transliterationSection(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "textformat.abc")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.color(.airActionPurple))
                .padding(.top, 2)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
                .lineSpacing(3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.color(.airActionPurple).opacity(0.06))
        )
    }

    private func meaningSection(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("含义")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(theme.textTertiary)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(theme.textPrimary)
                .lineSpacing(4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.cardBackground)
        )
    }

    private func contextSection(_ record: TranslationRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("语境信息")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            ForEach(record.contextItems) { item in
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.section)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(theme.textTertiary)
                    ForEach(Array(item.rows.prefix(5).enumerated()), id: \.offset) { _, row in
                        HStack(alignment: .top, spacing: 8) {
                            ForEach(Array(row.enumerated()), id: \.offset) { index, value in
                                if !value.isEmpty {
                                    Text(value)
                                        .font(.system(size: 12, weight: index == 0 ? .semibold : .regular))
                                        .foregroundColor(index == 0 ? theme.textPrimary : theme.textSecondary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .lineLimit(3)
                                }
                            }
                        }
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(theme.elevatedBackground)
                )
            }
            AIElementsDisclaimer()
        }
    }

    private func readingAction(icon: String, title: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 14, weight: .medium))
                Text(title).font(.system(size: 9))
            }
            .foregroundColor(tint ?? theme.textSecondary)
        }
        .buttonStyle(.plain)
    }

    private func shareText(_ record: TranslationRecord) {
        let text = "\(record.sourceText) \(record.targetText)\n\(record.sourceLanguageName)\n\(record.targetLanguageName)\n\n来自实时翻译"
        shareItems = [text]
        showShare = true
    }

    private func exportPDF(_ record: TranslationRecord) {
        do {
            let url = try PDFExporter.export(records: [record], title: record.languagePairTitle)
            shareItems = [url]
            showShare = true
        } catch {
            ToastCenter.shared.show(error.localizedDescription, icon: "exclamationmark.circle", color: .orange)
        }
    }
}
