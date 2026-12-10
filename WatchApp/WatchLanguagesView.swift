import SwiftUI

struct WatchLanguagesView: View {
    @AppStorage("watchTargetLanguage") private var targetCode = "zh"
    @State private var search = ""

    private var languages: [AppLanguage] {
        let base = LanguageCatalog.translatable
        guard !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(search)
                || $0.englishName.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        List {
            Section("目标语言") {
                ForEach(languages) { language in
                    Button {
                        targetCode = language.code
                    } label: {
                        HStack {
                            Text(language.flag)
                            Text(language.name)
                                .font(.body)
                            Spacer()
                            if targetCode == language.code {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .searchable(text: $search)
        .navigationTitle("语言")
    }
}
