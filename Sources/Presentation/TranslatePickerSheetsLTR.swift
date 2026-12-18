// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct SharePayloadLTR: Identifiable {
    let id = UUID()
    let itemsLTR: [Any]
}

struct ShareSheetLTR: UIViewControllerRepresentable {
    let itemsLTR: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: itemsLTR, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct LanguagePickerLTRSheet: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let titleLTR: String
    let optionsLTR: [LanguageLTR]
    let selectedCodeLTR: String
    let onSelectLTR: (LanguageLTR) -> Void

    @State private var queryLTR = ""
    @State private var offlineStatusesLTR: [String: OfflineModelLTRStatus] = [:]
    @State private var downloadingCodeLTR: String?

    private var filteredLTR: [LanguageLTR] {
        let trimmedLTR = queryLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTR.isEmpty else { return optionsLTR }
        return optionsLTR.filter {
            $0.langLTRName.localizedCaseInsensitiveContains(trimmedLTR)
                || $0.langLTREnglishName.localizedCaseInsensitiveContains(trimmedLTR)
                || $0.langLTRCode.localizedCaseInsensitiveContains(trimmedLTR)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredLTR) { languageLTR in
                HStack(spacing: 8) {
                    Button {
                        onSelectLTR(languageLTR)
                        dismissLTR()
                    } label: {
                        HStack(spacing: 12) {
                            Text(languageLTR.langLTRFlag).font(.system(size: 22))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(languageLTR.langLTRName).font(.system(size: 16, weight: .medium))
                                Text(languageLTR.langLTREnglishName).font(.system(size: 11)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if languageLTR.langLTRCode == selectedCodeLTR {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if let statusLTR = offlineStatusesLTR[languageLTR.langLTRCode],
                       languageLTR.langLTRCode != "auto" {
                        switch statusLTR {
                        case .downloadedLTR:
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(themeLTR.colorLTR(.ltrStatusSuccess, schemeLTRValue: colorSchemeLTR))
                        case .downloadingLTR:
                            ProgressView().scaleEffect(0.7)
                        case .notDownloadedLTR:
                            Button {
                                downloadLTR(languageLTR.langLTRCode)
                            } label: {
                                Image(systemName: "arrow.down.circle")
                                    .font(.system(size: 15))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    .frame(width: 30, height: 30)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                        case .unsupportedLTR:
                            EmptyView()
                        }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $queryLTR, prompt: "搜索语言")
            .task {
                if offlineStatusesLTR.isEmpty {
                    offlineStatusesLTR = await appLTR.offlineFeatureLTR.refreshLTRStatuses()
                }
            }
            .navigationTitle(titleLTR)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismissLTR() }
                }
            }
        }
    }

    private func downloadLTR(_ codeLTR: String) {
        guard downloadingCodeLTR == nil else { return }
        downloadingCodeLTR = codeLTR
        offlineStatusesLTR[codeLTR] = .downloadingLTR(0)
        Task {
            do {
                try await appLTR.offlineFeatureLTR.downloadLTR(codeLTR)
                offlineStatusesLTR = await appLTR.offlineFeatureLTR.refreshLTRStatuses()
            } catch {
                offlineStatusesLTR[codeLTR] = .notDownloadedLTR
            }
            downloadingCodeLTR = nil
        }
    }
}

struct ModelPickerLTRSheet: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @Binding var selectedModelLTR: TranslationLTRModel
    let onSelectLTR: (TranslationLTRModel) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(TranslationLTRModel.allCases) { modelLTR in
                        Button {
                            if modelLTR.modelLTRIsPremium && !membershipLTR.isProLTR {
                                dismissLTR()
                                Task {
                                    try? await Task.sleep(nanoseconds: 350_000_000)
                                    membershipLTR.requestEntitlementLTR(sourceLTRValue: "model") {
                                        selectedModelLTR = modelLTR
                                        onSelectLTR(modelLTR)
                                    }
                                }
                                return
                            }
                            selectedModelLTR = modelLTR
                            onSelectLTR(modelLTR)
                            dismissLTR()
                        } label: {
                            HStack(spacing: 13) {
                                Image(systemName: modelLTR.modelLTRSymbol)
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    .frame(width: 42, height: 42)
                                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(modelLTR.modelLTRTitle).font(.system(size: 16, weight: .semibold))
                                        if modelLTR.modelLTRIsPremium {
                                            Text("高级")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 5)
                                                .padding(.vertical, 2)
                                                .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR), in: Capsule())
                                        }
                                    }
                                    Text(modelLTR.modelLTRSummary).font(.system(size: 12)).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedModelLTR == modelLTR {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                }
                            }
                            .padding(14)
                            .ltrGlassCard(cornerLTR: 18)
                            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(LTRBackgroundView())
            .navigationTitle("选择翻译模型")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismissLTR() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
