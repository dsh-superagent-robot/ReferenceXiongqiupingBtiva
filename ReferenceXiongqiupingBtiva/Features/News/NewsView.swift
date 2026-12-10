import SwiftUI

struct NewsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var network = NetworkMonitor.shared
    @EnvironmentObject private var router: AppRouter

    @State private var showChannels = false
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var loadError = false
    @State private var selectedArticle: NewsArticle?
    @State private var showSearch = false

    private var selectedChannels: [NewsChannel] {
        NewsSeed.channels.filter { settings.newsSources.contains($0.id) }
    }

    private var filteredArticles: [NewsArticle] {
        guard !settings.newsSources.isEmpty else { return [] }
        let base = NewsSeed.articles.filter { settings.newsSources.contains($0.sourceID) }
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        return base.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
                || $0.translatedTitle.localizedCaseInsensitiveContains(trimmed)
                || $0.summary.localizedCaseInsensitiveContains(trimmed)
                || $0.source.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(
                title: "新闻阅读",
                subtitle: selectedChannels.isEmpty ? "选择频道，开始双语阅读" : "\(selectedChannels.count) 个频道 · 双语阅读",
                trailing: AnyView(
                    HStack(spacing: 8) {
                        CircleIconButton(icon: "magnifyingglass", size: 40) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showSearch.toggle()
                                if !showSearch { searchText = "" }
                            }
                        }
                        CircleIconButton(icon: "slider.horizontal.3", size: 40) {
                            showChannels = true
                        }
                    }
                )
            )

            if showSearch {
                SearchField(text: $searchText, placeholder: "搜索新闻标题、来源")
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    if isLoading {
                        loadingView
                    } else if loadError {
                        errorView
                    } else if settings.newsSources.isEmpty {
                        emptyChannelsView
                    } else if filteredArticles.isEmpty {
                        emptyResultsView
                    } else {
                        ForEach(filteredArticles) { article in
                            Button {
                                selectedArticle = article
                            } label: {
                                newsCard(article)
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 40)
                .frame(maxWidth: 780)
                .frame(maxWidth: .infinity)
            }
            .refreshable {
                await refresh()
            }
        }
        .sheet(isPresented: $showChannels) {
            NewsChannelView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .fullScreenCover(item: $selectedArticle) { article in
            ArticleView(article: article)
        }
        .onAppear {
            if !settings.newsSources.isEmpty, !isLoading, filteredArticles.isEmpty, !loadError {
                Task { await refresh() }
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView().tint(theme.accent)
            Text("正在加载新闻…")
                .font(.system(size: 12))
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    private var errorView: some View {
        EmptyStateView(
            icon: "exclamationmark.triangle",
            title: "加载失败",
            message: "加载时发生错误，请稍后重试。",
            actionTitle: "重试"
        ) {
            Task { await refresh() }
        }
        .padding(.top, 50)
    }

    private var emptyChannelsView: some View {
        VStack(spacing: 20) {
            EmptyStateView(
                icon: "newspaper",
                title: "还没有选择频道",
                message: "选择你感兴趣的新闻来源，之后这里会显示双语新闻。",
                actionTitle: "选择频道"
            ) {
                showChannels = true
            }
            channelPreview
        }
        .padding(.top, 30)
    }

    private var channelPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("推荐频道")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(theme.textSecondary)
            HStack(spacing: 8) {
                ForEach(NewsSeed.channels.filter { ["associated-press", "national-geographic", "the-washington-post"].contains($0.id) }) { channel in
                    Button {
                        settings.newsSources = [channel.id]
                        showChannels = true
                    } label: {
                        Text(channel.name)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(theme.textPrimary)
                            .lineLimit(1)
                            .padding(.horizontal, 12)
                            .frame(height: 34)
                            .background(Capsule().fill(theme.cardBackground))
                            .overlay(Capsule().stroke(theme.separator.opacity(0.5), lineWidth: 0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var emptyResultsView: some View {
        Group {
            if !searchText.isEmpty {
                EmptyStateView(icon: "magnifyingglass", title: "未找到结果", message: "检查拼写，或换一个关键词。")
            } else {
                EmptyStateView(icon: "newspaper", title: "这里还没有内容", message: "所选频道暂时没有新的文章。", actionTitle: "管理频道") {
                    showChannels = true
                }
            }
        }
        .padding(.top, 60)
    }

    private func newsCard(_ article: NewsArticle) -> some View {
        HStack(alignment: .top, spacing: 13) {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: UInt32(article.gradientStart, radix: 16) ?? 0x3A7BD5),
                             Color(hex: UInt32(article.gradientEnd, radix: 16) ?? 0x00D2FF)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: article.imageSymbol)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundColor(.white)
            }
            .frame(width: 98, height: 98)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Text(article.source)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(theme.accent)
                    Text("·")
                        .foregroundColor(theme.textTertiary)
                    Text(relativeTime(article.publishedAt))
                        .font(.system(size: 10))
                        .foregroundColor(theme.textTertiary)
                }
                Text(article.translatedTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Text(article.title)
                    .font(.system(size: 11))
                    .foregroundColor(theme.textTertiary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(theme.separator.opacity(0.35), lineWidth: 0.7)
        )
        .shadow(color: .black.opacity(theme.isDark ? 0.25 : 0.04), radius: 10, x: 0, y: 4)
    }

    private func relativeTime(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    private func refresh() async {
        guard !settings.newsSources.isEmpty else { return }
        isLoading = true
        loadError = false
        try? await Task.sleep(nanoseconds: 650_000_000)
        if !network.isConnected {
            loadError = true
        }
        isLoading = false
    }
}
