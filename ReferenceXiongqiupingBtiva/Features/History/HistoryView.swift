import SwiftUI
import UIKit

struct HistoryView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var store = TranslationStore.shared
    @EnvironmentObject private var router: AppRouter

    @State private var favoritesOnly: Bool
    @State private var searchText = ""
    @State private var isSelecting = false
    @State private var selectedIDs: Set<String> = []
    @State private var showDeleteConfirm = false
    @State private var showClearConfirm = false
    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var deleteTarget: Set<String> = []
    @State private var isExporting = false

    init(initialFavorites: Bool) {
        _favoritesOnly = State(initialValue: initialFavorites)
    }

    private var results: [TranslationRecord] {
        store.search(searchText, favoritesOnly: favoritesOnly)
    }

    private var title: String { favoritesOnly ? "收藏" : "历史记录" }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(
                title: title,
                subtitle: "\(results.count) 条翻译",
                trailing: AnyView(
                    HStack(spacing: 8) {
                        if !isSelecting {
                            Menu {
                                Button {
                                    isSelecting = true
                                } label: {
                                    Label("选择记录", systemImage: "checkmark.circle")
                                }
                                Button {
                                    exportAll()
                                } label: {
                                    Label("导出全部 PDF", systemImage: "doc.richtext")
                                }
                                Button(role: .destructive) {
                                    showClearConfirm = true
                                } label: {
                                    Label("清空全部历史", systemImage: "trash")
                                }
                                Button {
                                    ToastCenter.shared.show("长按或左滑单条记录可快速操作", icon: "info.circle")
                                } label: {
                                    Label("更多选项", systemImage: "ellipsis")
                                }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(theme.textPrimary)
                                    .frame(width: 40, height: 40)
                                    .background(Circle().fill(theme.fieldBackground))
                            }
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isSelecting.toggle()
                                    selectedIDs.removeAll()
                                }
                            } label: {
                                Text(isSelecting ? "完成" : "选择")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(theme.accent)
                                    .padding(.horizontal, 12)
                                    .frame(height: 36)
                                    .background(Capsule().fill(theme.accent.opacity(0.10)))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("historySelectButton")
                        }
                    }
                )
            )

            VStack(spacing: 12) {
                PillSegmentedControl(items: ["历史", "收藏"], selected: Binding(
                    get: { favoritesOnly ? 1 : 0 },
                    set: { favoritesOnly = $0 == 1 }
                ))
                SearchField(text: $searchText, placeholder: "搜索原文、译文或语言")
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)

            if results.isEmpty {
                Spacer()
                emptyState
                Spacer()
            } else {
                list
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isSelecting {
                selectionBar
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
        .alert("删除选中的翻译？", isPresented: $showDeleteConfirm) {
            Button("删除", role: .destructive) {
                store.delete(ids: deleteTarget)
                selectedIDs.subtract(deleteTarget)
                deleteTarget.removeAll()
                if selectedIDs.isEmpty { isSelecting = false }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后无法恢复。")
        }
        .alert("清空全部历史？", isPresented: $showClearConfirm) {
            Button("清空", role: .destructive) {
                store.clearAll()
                selectedIDs.removeAll()
                isSelecting = false
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这只会删除本机上的翻译记录，无法恢复。")
        }
        .overlay {
            if isExporting {
                ProgressView("正在生成 PDF…")
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .onChange(of: favoritesOnly) { _ in
            isSelecting = false
            selectedIDs.removeAll()
        }
    }

    private var emptyState: some View {
        Group {
            if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "检查拼写，或试试新的搜索。",
                    message: "可以搜索原文、译文或语言名称。"
                )
            } else if favoritesOnly {
                EmptyStateView(
                    icon: "star",
                    title: "收藏的翻译会显示在这里。",
                    message: "在译文卡片或历史记录上点击星标即可收藏。",
                    actionTitle: "去翻译"
                ) {
                    router.open(.translate)
                }
            } else {
                EmptyStateView(
                    icon: "clock.arrow.circlepath",
                    title: "创建第一条翻译后，它会出现在这里。",
                    message: "文本、相机、语音和对话的翻译都会自动保存。",
                    actionTitle: "开始翻译"
                ) {
                    router.open(.translate)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: favoritesOnly && searchText.isEmpty ? 402 : 300)
    }

    private var list: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 10) {
                ForEach(results) { record in
                    row(record)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, isSelecting ? 100 : 30)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
    }

    private func row(_ record: TranslationRecord) -> some View {
        let selected = selectedIDs.contains(record.id)
        return HStack(alignment: .top, spacing: 12) {
            if isSelecting {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(selected ? theme.accent : theme.textTertiary)
                    .padding(.top, 12)
            }
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Text(record.languagePairTitle)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(theme.accent)
                    Text("·")
                        .foregroundColor(theme.textTertiary)
                    Text(record.source.displayName)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(theme.textTertiary)
                    Spacer()
                    Text(Self.dateFormatter.string(from: record.dateCreate))
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                }
                Text(record.sourceText)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(2)
                Text(record.targetText)
                    .font(.system(size: 13))
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(2)
            }
            if !isSelecting {
                Button {
                    store.toggleFavorite(record.id)
                    ToastCenter.shared.show(record.isFavorite ? "已取消收藏" : "已加入收藏", icon: record.isFavorite ? "star" : "star.fill")
                } label: {
                    Image(systemName: record.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(record.isFavorite ? theme.warning : theme.textTertiary)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(selected ? theme.accent.opacity(0.5) : theme.separator.opacity(0.35), lineWidth: selected ? 1.2 : 0.7)
        )
        .contentShape(Rectangle())
        .accessibilityIdentifier("historyRow")
        .onTapGesture {
            if isSelecting {
                if selected { selectedIDs.remove(record.id) } else { selectedIDs.insert(record.id) }
            } else {
                router.openReading(recordID: record.id)
            }
        }
        .contextMenu {
            Button {
                UIPasteboard.general.string = record.targetText
                ToastCenter.shared.show("译文已复制")
            } label: {
                Label("复制译文", systemImage: "doc.on.doc")
            }
            Button {
                shareItems = [record.sourceText + "\n" + record.targetText]
                showShare = true
            } label: {
                Label("分享", systemImage: "square.and.arrow.up")
            }
            Button {
                store.toggleFavorite(record.id)
            } label: {
                Label(record.isFavorite ? "取消收藏" : "收藏", systemImage: record.isFavorite ? "star.slash" : "star")
            }
            Button(role: .destructive) {
                deleteTarget = [record.id]
                showDeleteConfirm = true
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                deleteTarget = [record.id]
                showDeleteConfirm = true
            } label: {
                Label("删除", systemImage: "trash")
            }
            Button {
                store.toggleFavorite(record.id)
            } label: {
                Label(record.isFavorite ? "取消收藏" : "收藏", systemImage: record.isFavorite ? "star.slash" : "star")
            }
            .tint(theme.warning)
        }
    }

    private var selectionBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("已选择 \(selectedIDs.count) 条")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Button(selectedIDs.count == results.count ? "取消全选" : "全选") {
                    if selectedIDs.count == results.count {
                        selectedIDs.removeAll()
                    } else {
                        selectedIDs = Set(results.map(\.id))
                    }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(theme.accent)
            }
            HStack(spacing: 8) {
                selectionButton(icon: "doc.richtext", title: "导出") {
                    exportSelected()
                }
                selectionButton(icon: "trash", title: "删除", tint: theme.danger) {
                    deleteTarget = selectedIDs
                    showDeleteConfirm = true
                }
                selectionButton(icon: "plus.bubble", title: "新建翻译") {
                    router.open(.translate)
                }
                selectionButton(icon: "xmark", title: "取消") {
                    isSelecting = false
                    selectedIDs.removeAll()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) { DividerLine() }
    }

    private func selectionButton(icon: String, title: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 15, weight: .medium))
                Text(title).font(.system(size: 9))
            }
            .foregroundColor(tint ?? theme.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(theme.fieldBackground)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func exportSelected() {
        let selected = results.filter { selectedIDs.contains($0.id) }
        guard !selected.isEmpty else {
            ToastCenter.shared.show("请先选择要导出的记录", icon: "checkmark.circle", color: .orange)
            return
        }
        export(records: selected, title: "已选翻译")
    }

    private func exportAll() {
        let records = favoritesOnly ? store.favorites : store.sortedRecords
        guard !records.isEmpty else {
            ToastCenter.shared.show("没有可导出的记录", icon: "doc", color: .orange)
            return
        }
        export(records: records, title: favoritesOnly ? "我的收藏" : "我的翻译")
    }

    private func export(records: [TranslationRecord], title: String) {
        isExporting = true
        DispatchQueue.global(qos: .userInteractive).async {
            do {
                let url = try PDFExporter.export(records: records, title: title)
                DispatchQueue.main.async {
                    isExporting = false
                    shareItems = [url]
                    showShare = true
                }
            } catch {
                DispatchQueue.main.async {
                    isExporting = false
                    ToastCenter.shared.show(error.localizedDescription, icon: "exclamationmark.circle", color: .orange)
                }
            }
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM月dd日 HH:mm"
        return formatter
    }()
}
