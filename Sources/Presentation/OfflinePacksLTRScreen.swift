// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct OfflinePacksLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var statusesLTR: [String: OfflineModelLTRStatus] = [:]
    @State private var searchTextLTR = ""
    @State private var errorMessageLTR: String?
    @State private var deleteCodeLTR: String?
    @State private var isRefreshingLTR = false
    @State private var pollTaskLTR: Task<Void, Never>?

    private var displayedLanguagesLTR: [LanguageLTR] {
        let trimmedLTR = searchTextLTR.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLTR.isEmpty else { return LanguageLTRCatalog.allLTR }
        return LanguageLTRCatalog.allLTR.filter {
            $0.langLTRName.localizedCaseInsensitiveContains(trimmedLTR)
                || $0.langLTREnglishName.localizedCaseInsensitiveContains(trimmedLTR)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "离线语言包", subtitleLTR: "下载后无需网络即可翻译")
            ScrollView {
                VStack(spacing: 12) {
                    infoCardLTR
                    searchBarLTR
                    LazyVStack(spacing: 8) {
                        ForEach(displayedLanguagesLTR) { languageLTR in
                            languageRowLTR(languageLTR)
                        }
                    }
                    Text("英语已内置，无需下载。其他语言包仅在设备端使用，不会上传你的翻译内容。")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .task {
            await refreshLTR()
            startPollingLTR()
        }
        .onDisappear {
            pollTaskLTR?.cancel()
            pollTaskLTR = nil
        }
        .alert("提示", isPresented: Binding(
            get: { errorMessageLTR != nil },
            set: { if !$0 { errorMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessageLTR ?? "")
        }
        .confirmationDialog("删除离线语言包？", isPresented: Binding(
            get: { deleteCodeLTR != nil },
            set: { if !$0 { deleteCodeLTR = nil } }
        ), titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                if let codeLTR = deleteCodeLTR {
                    deletePackLTR(codeLTR)
                }
                deleteCodeLTR = nil
            }
            Button("取消", role: .cancel) { deleteCodeLTR = nil }
        } message: {
            Text("删除后需要重新下载才能离线使用。")
        }
    }

    private var infoCardLTR: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.down.circle.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrActionGreen, schemeLTRValue: colorSchemeLTR))
            VStack(alignment: .leading, spacing: 3) {
                Text("离线也能翻译")
                    .font(.system(size: 14, weight: .semibold))
                Text("下载源语言和目标语言的语言包后，在文本翻译页开启离线模式即可。")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isRefreshingLTR {
                ProgressView().scaleEffect(0.75)
            }
        }
        .padding(15)
        .ltrGlassCard(cornerLTR: 18)
    }

    private var searchBarLTR: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            TextField("搜索语言", text: $searchTextLTR)
                .font(.system(size: 14))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func languageRowLTR(_ languageLTR: LanguageLTR) -> some View {
        let statusLTR = statusesLTR[languageLTR.langLTRCode] ?? .notDownloadedLTR
        return HStack(spacing: 11) {
            Text(languageLTR.langLTRFlag).font(.system(size: 22))
            VStack(alignment: .leading, spacing: 2) {
                Text(languageLTR.langLTRName)
                    .font(.system(size: 14, weight: .semibold))
                Text(LanguageLTRCatalog.nameLTR(languageLTR.langLTRCode) == languageLTR.langLTRName ? languageLTR.langLTREnglishName : languageLTR.langLTREnglishName)
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            switch statusLTR {
            case .downloadedLTR:
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 17))
                    .foregroundStyle(themeLTR.colorLTR(.ltrStatusSuccess, schemeLTRValue: colorSchemeLTR))
                if languageLTR.langLTRCode != "en" {
                    Button {
                        deleteCodeLTR = languageLTR.langLTRCode
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                            .frame(width: 30, height: 30)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            case .downloadingLTR(let progressLTR):
                HStack(spacing: 6) {
                    ProgressView(value: progressLTR)
                        .frame(width: 42)
                    Text("\(Int(progressLTR * 100))%")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            case .notDownloadedLTR:
                Button {
                    downloadLTR(languageLTR.langLTRCode)
                } label: {
                    Text("下载")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            case .unsupportedLTR:
                Text("不支持离线")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .ltrGlassCard(cornerLTR: 15)
    }

    private func refreshLTR() async {
        isRefreshingLTR = true
        let refreshedLTR = await appLTR.offlineFeatureLTR.refreshLTRStatuses()
        await MainActor.run {
            statusesLTR = refreshedLTR
            isRefreshingLTR = false
        }
    }

    private func startPollingLTR() {
        pollTaskLTR?.cancel()
        pollTaskLTR = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                if Task.isCancelled { break }
                let refreshedLTR = await appLTR.offlineFeatureLTR.refreshLTRStatuses()
                await MainActor.run { statusesLTR = refreshedLTR }
            }
        }
    }

    private func downloadLTR(_ codeLTR: String) {
        Task {
            do {
                try await appLTR.offlineFeatureLTR.downloadLTR(codeLTR)
                await refreshLTR()
            } catch {
                await MainActor.run {
                    errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "语言包下载失败，请稍后重试"
                }
            }
        }
    }

    private func deletePackLTR(_ codeLTR: String) {
        Task {
            do {
                try await appLTR.offlineFeatureLTR.deleteLTR(codeLTR)
                await refreshLTR()
            } catch {
                await MainActor.run {
                    errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "删除语言包失败"
                }
            }
        }
    }
}
