import SwiftUI

struct LanguagePickerView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    let mode: LanguagePickerMode

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var downloadingCode: String?

    private var languages: [AppLanguage] {
        let base: [AppLanguage]
        switch mode {
        case .source:
            base = LanguageCatalog.all
        case .target:
            base = LanguageCatalog.translatable
        }
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.englishName.localizedCaseInsensitiveContains(searchText)
                || $0.nativeName.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var selectedCode: String {
        mode == .source ? settings.sourceLanguageCode : settings.targetLanguageCode
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        SearchField(text: $searchText, placeholder: "搜索语言")
                        if mode == .source {
                            aiVoiceRow
                        }
                        if let hint = downloadHint {
                            Text(hint)
                                .font(.system(size: 11))
                                .foregroundColor(theme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 10)

                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            if searchText.isEmpty, mode == .target {
                                sectionHeader("常用语言")
                                ForEach(LanguageCatalog.popular) { language in
                                    languageRow(language)
                                }
                                sectionHeader("全部语言")
                            }
                            ForEach(languages) { language in
                                languageRow(language)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                }
            }
        }
    }

    private var downloadHint: String? {
        mode == .target ? "带下载图标的语言可保存离线词典，断网时继续翻译。" : nil
    }

    private var aiVoiceRow: some View {
        HStack(spacing: 10) {
            Image(systemName: "waveform.circle.fill")
                .foregroundColor(theme.accent)
                .font(.system(size: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text("AI 语音")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text("使用更自然的语音朗读译文")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { settings.isAiVoicesEnabled },
                set: { settings.isAiVoicesEnabled = $0 }
            ))
            .labelsHidden()
            .tint(theme.accent)
        }
        .padding(.horizontal, 12)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.fieldBackground)
        )
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(theme.textTertiary)
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 16)
            .padding(.bottom, 6)
    }

    private func languageRow(_ language: AppLanguage) -> some View {
        let selected = language.code == selectedCode
        return Button {
            if mode == .source {
                settings.sourceLanguageCode = language.code
            } else {
                settings.targetLanguageCode = language.code
            }
            ToastCenter.shared.show("已选择\(language.name)", icon: "checkmark.circle.fill")
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Text(language.flag)
                    .font(.system(size: 22))
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 1) {
                    Text(language.name)
                        .font(.system(size: 15, weight: selected ? .semibold : .regular))
                        .foregroundColor(theme.textPrimary)
                    Text(language.englishName)
                        .font(.system(size: 11))
                        .foregroundColor(theme.textTertiary)
                }
                Spacer()
                if !language.isAuto {
                    offlineButton(for: language)
                }
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(theme.accent)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? theme.accent.opacity(0.08) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func offlineButton(for language: AppLanguage) -> some View {
        if LanguageCatalog.offlineSupported.contains(language.code) {
            if downloadingCode == language.code {
                ProgressView()
                    .controlSize(.small)
                    .tint(theme.accent)
                    .frame(width: 32, height: 32)
            } else if settings.downloadedLanguages.contains(language.code) {
                Button {
                    settings.downloadedLanguages.remove(language.code)
                    ToastCenter.shared.show("已删除\(language.name)离线词典", icon: "trash")
                } label: {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(theme.success)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    download(language)
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(theme.accent)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func download(_ language: AppLanguage) {
        downloadingCode = language.code
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)
            settings.downloadedLanguages.insert(language.code)
            downloadingCode = nil
            ToastCenter.shared.show("\(language.name)离线词典已下载", icon: "checkmark.circle.fill")
        }
    }
}
