// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct HistoryLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let initialFavoritesLTR: Bool

    @State private var snapshotLTR: TranslationsLTRSnapshot?
    @State private var selectedTabLTR = 0
    @State private var searchTextLTR = ""
    @State private var isLoadingLTR = false
    @State private var isEditingLTR = false
    @State private var selectedIDsLTR: Set<UUID> = []
    @State private var errorMessageLTR: String?
    @State private var showDeleteAllAlertLTR = false
    @State private var showDeleteSelectedAlertLTR = false
    @State private var sharePayloadLTR: SharePayloadLTR?
    @State private var showMenuLTR = false

    init(initialFavoritesLTR: Bool) {
        self.initialFavoritesLTR = initialFavoritesLTR
        _selectedTabLTR = State(initialValue: initialFavoritesLTR ? 1 : 0)
    }

    private var allRecordsLTR: [TranslationsLTRRecord] {
        guard let snapshotLTR else { return [] }
        return EditLTRRules.sortedLTROverview(snapshotLTR, queryLTR: searchTextLTR)
    }

    private var displayedRecordsLTR: [TranslationsLTRRecord] {
        selectedTabLTR == 0 ? allRecordsLTR : allRecordsLTR.filter(\.recordLTRIsFavorite)
    }

    var body: some View {
        VStack(spacing: 0) {
            headerLTR
            if !isEditingLTR {
                tabBarLTR
                searchBarLTR
            }
            contentLTR
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom) {
            if isEditingLTR {
                multiSelectBarLTR
            }
        }
        .confirmationDialog("更多操作", isPresented: $showMenuLTR, titleVisibility: .visible) {
            Button("选择记录") {
                isEditingLTR = true
                selectedIDsLTR = []
            }
            Button("导出全部") { exportAllLTR() }
            Button("清空当前列表", role: .destructive) { showDeleteAllAlertLTR = true }
            Button("取消", role: .cancel) {}
        }
        .confirmationDialog("删除所选记录？", isPresented: $showDeleteSelectedAlertLTR, titleVisibility: .visible) {
            Button("删除", role: .destructive) { deleteSelectedLTR() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("删除后无法恢复。")
        }
        .confirmationDialog("清空当前列表？", isPresented: $showDeleteAllAlertLTR, titleVisibility: .visible) {
            Button("清空", role: .destructive) { deleteAllLTR() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这将删除当前列表中的全部记录，收藏也会一并移除。")
        }
        .alert("提示", isPresented: Binding(
            get: { errorMessageLTR != nil },
            set: { if !$0 { errorMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessageLTR ?? "")
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .task { await reloadLTR() }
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
                Text("历史与收藏")
                    .font(.system(size: 22, weight: .bold))
                Text("\(allRecordsLTR.count) 条翻译记录")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isEditingLTR {
                Button("完成") {
                    isEditingLTR = false
                    selectedIDsLTR = []
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            } else {
                Button {
                    showMenuLTR = true
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("更多操作")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private var tabBarLTR: some View {
        HStack(spacing: 0) {
            tabButtonLTR("历史", indexLTR: 0)
            tabButtonLTR("收藏", indexLTR: 1)
        }
        .padding(4)
        .background(themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR), in: Capsule())
        .padding(.horizontal, 18)
        .padding(.bottom, 8)
    }

    private func tabButtonLTR(_ titleLTR: String, indexLTR: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { selectedTabLTR = indexLTR }
        } label: {
            HStack(spacing: 5) {
                Text(titleLTR)
                Text("\(indexLTR == 0 ? allRecordsLTR.count : allRecordsLTR.filter(\.recordLTRIsFavorite).count)")
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(selectedTabLTR == indexLTR ? .white.opacity(0.22) : themeLTR.colorLTR(.ltrLabelTertiary, schemeLTRValue: colorSchemeLTR), in: Capsule())
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(selectedTabLTR == indexLTR ? .white : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(selectedTabLTR == indexLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .clear)
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var searchBarLTR: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            TextField("搜索原文或译文", text: $searchTextLTR)
                .font(.system(size: 14))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !searchTextLTR.isEmpty {
                Button {
                    searchTextLTR = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .padding(.horizontal, 18)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var contentLTR: some View {
        if isLoadingLTR && snapshotLTR == nil {
            VStack { Spacer(); ProgressView("正在加载记录…"); Spacer() }
        } else if displayedRecordsLTR.isEmpty {
            ScrollView {
                LTREmptyState(
                    symbolLTR: selectedTabLTR == 1 ? "heart" : "clock.arrow.circlepath",
                    titleLTR: emptyTitleLTR,
                    messageLTR: emptyMessageLTR
                )
                .padding(.top, 32)
            }
        } else {
            List {
                ForEach(displayedRecordsLTR) { recordLTR in
                    Button {
                        if isEditingLTR {
                            toggleSelectionLTR(recordLTR.id)
                        } else {
                            navigationLTR.pushLTR(.readingLTR(recordLTR.id))
                        }
                    } label: {
                        HStack(spacing: 10) {
                            if isEditingLTR {
                                Image(systemName: selectedIDsLTR.contains(recordLTR.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 19))
                                    .foregroundStyle(selectedIDsLTR.contains(recordLTR.id) ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .secondary)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text("\(recordLTR.recordLTRSourceName) → \(recordLTR.recordLTRTargetName)")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    Spacer()
                                    Text(sourceIconLTR(recordLTR.recordLTRTextSource))
                                        .font(.system(size: 8, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                    if recordLTR.recordLTRIsFavorite {
                                        Image(systemName: "heart.fill")
                                            .font(.system(size: 9))
                                            .foregroundStyle(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR))
                                    }
                                }
                                Text(recordLTR.recordLTRSourceText)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                Text(recordLTR.recordLTRTargetText)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                Text(relativeDateLTR(recordLTR.recordLTRDateCreate))
                                    .font(.system(size: 9))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        if !isEditingLTR {
                            Button(role: .destructive) {
                                deleteRecordLTR(recordLTR)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                            Button {
                                toggleFavoriteLTR(recordLTR)
                            } label: {
                                Label(recordLTR.recordLTRIsFavorite ? "取消收藏" : "收藏", systemImage: recordLTR.recordLTRIsFavorite ? "heart.slash" : "heart")
                            }
                            .tint(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR))
                        }
                    }
                    .contextMenu {
                        Button {
                            UIPasteboard.general.string = recordLTR.recordLTRTargetText
                        } label: {
                            Label("复制译文", systemImage: "doc.on.doc")
                        }
                        Button {
                            sharePayloadLTR = SharePayloadLTR(itemsLTR: ["\(recordLTR.recordLTRSourceText)\n\n\(recordLTR.recordLTRTargetText)"])
                        } label: {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                        Button(role: .destructive) {
                            deleteRecordLTR(recordLTR)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .refreshable { await reloadLTR() }
        }
    }

    private var multiSelectBarLTR: some View {
        HStack(spacing: 0) {
            multiActionLTR("导出", "square.and.arrow.up") { exportSelectedLTR() }
                .disabled(selectedIDsLTR.isEmpty)
            multiActionLTR("删除", "trash") { showDeleteSelectedAlertLTR = true }
                .disabled(selectedIDsLTR.isEmpty)
            multiActionLTR("新建", "plus.bubble") {
                navigationLTR.navigateLTR(.translateLTR)
            }
            multiActionLTR("取消", "xmark") {
                isEditingLTR = false
                selectedIDsLTR = []
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private func multiActionLTR(_ titleLTR: String, _ symbolLTR: String, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            VStack(spacing: 3) {
                Image(systemName: symbolLTR).font(.system(size: 16, weight: .medium))
                Text(titleLTR).font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var emptyTitleLTR: String {
        if selectedTabLTR == 1 { return "还没有收藏" }
        if !searchTextLTR.isEmpty { return "没有找到匹配的翻译" }
        return "还没有翻译记录"
    }

    private var emptyMessageLTR: String {
        if selectedTabLTR == 1 { return "你收藏的译文会出现在这里。" }
        if !searchTextLTR.isEmpty { return "检查拼写或尝试新的搜索。" }
        return "完成第一次翻译后，记录会出现在这里。"
    }

    private func sourceIconLTR(_ sourceLTR: String) -> String {
        switch sourceLTR {
        case "camera": return "相机"
        case "voice": return "语音"
        case "chat": return "对话"
        default: return "文本"
        }
    }

    private func relativeDateLTR(_ dateLTR: Date) -> String {
        let formatterLTR = RelativeDateTimeFormatter()
        formatterLTR.locale = Locale(identifier: "zh_CN")
        formatterLTR.unitsStyle = .short
        return formatterLTR.localizedString(for: dateLTR, relativeTo: Date())
    }

    private func toggleSelectionLTR(_ idLTR: UUID) {
        if selectedIDsLTR.contains(idLTR) {
            selectedIDsLTR.remove(idLTR)
        } else {
            selectedIDsLTR.insert(idLTR)
        }
    }

    private func reloadLTR() async {
        isLoadingLTR = true
        defer { isLoadingLTR = false }
        do {
            snapshotLTR = try await appLTR.translationsFeatureLTR.loadLTROverview()
        } catch {
            errorMessageLTR = "无法读取翻译记录"
        }
    }

    private func toggleFavoriteLTR(_ recordLTR: TranslationsLTRRecord) {
        Task {
            do {
                snapshotLTR = try await appLTR.toggleFavoriteLTR(recordLTR.id)
            } catch {
                await MainActor.run { errorMessageLTR = "收藏操作失败" }
            }
        }
    }

    private func deleteRecordLTR(_ recordLTR: TranslationsLTRRecord) {
        Task {
            do {
                snapshotLTR = try await appLTR.deleteLTRRecord(recordLTR.id)
                await MainActor.run { selectedIDsLTR.remove(recordLTR.id) }
            } catch {
                await MainActor.run { errorMessageLTR = "删除失败，请重试" }
            }
        }
    }

    private func deleteSelectedLTR() {
        let recordsLTR = displayedRecordsLTR.filter { selectedIDsLTR.contains($0.id) }
        Task {
            for recordLTR in recordsLTR {
                _ = try? await appLTR.deleteLTRRecord(recordLTR.id)
            }
            await MainActor.run {
                selectedIDsLTR = []
                isEditingLTR = false
            }
            await reloadLTR()
        }
    }

    private func deleteAllLTR() {
        let idsLTR = displayedRecordsLTR.map(\.id)
        Task {
            for idLTR in idsLTR {
                _ = try? await appLTR.deleteLTRRecord(idLTR)
            }
            await reloadLTR()
        }
    }

    private func exportSelectedLTR() {
        let recordsLTR = displayedRecordsLTR.filter { selectedIDsLTR.contains($0.id) }
        exportLTR(recordsLTR)
    }

    private func exportAllLTR() {
        exportLTR(displayedRecordsLTR)
    }

    private func exportLTR(_ recordsLTR: [TranslationsLTRRecord]) {
        guard !recordsLTR.isEmpty else {
            errorMessageLTR = "当前没有可导出的记录"
            return
        }
        do {
            let urlLTR = try PDFLTRExporter.exportLTR(
                groupLTRValue: PDFTranslationGroupLTR(
                    languagePairTitleLTR: "实时翻译记录",
                    pdfTranslationsLTR: recordsLTR.map(\.recordLTRSourceText),
                    sourceTextLTR: recordsLTR.map(\.recordLTRSourceText),
                    targetTextLTR: recordsLTR.map(\.recordLTRTargetText)
                ),
                titleLTRValue: "实时翻译记录"
            )
            sharePayloadLTR = SharePayloadLTR(itemsLTR: [urlLTR])
        } catch {
            errorMessageLTR = "导出 PDF 失败，请稍后重试"
        }
    }
}
