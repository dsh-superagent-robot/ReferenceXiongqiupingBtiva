import SwiftUI

struct NewsChannelView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var segment = 0
    @State private var searchText = ""

    private var channels: [NewsChannel] {
        var base: [NewsChannel]
        switch segment {
        case 0:
            base = NewsSeed.channels
        case 1:
            base = NewsSeed.channels.filter { !$0.isGoogleNews }
        default:
            base = NewsSeed.channels.filter { settings.newsSources.contains($0.id) }
        }
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        return base.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                SheetHandle()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("新闻频道")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        Text("已选择 \(settings.newsSources.count) 个频道")
                            .font(.system(size: 12))
                            .foregroundColor(theme.textSecondary)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(theme.textSecondary)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(theme.fieldBackground))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 10)

                VStack(spacing: 10) {
                    PillSegmentedControl(items: ["全部", "频道", "已选"], selected: $segment)
                    SearchField(text: $searchText, placeholder: "搜索频道")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

                if channels.isEmpty {
                    Spacer()
                    EmptyStateView(icon: "newspaper", title: "还没有订阅频道", message: "在「全部」里选择你感兴趣的新闻来源。")
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(channels) { channel in
                                channelRow(channel)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 120)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    HStack {
                        Text("已选择 \(settings.newsSources.count) 个频道")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.textSecondary)
                        Spacer()
                        if !settings.newsSources.isEmpty {
                            Button("清空已选") {
                                settings.newsSources = []
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.danger)
                        }
                        Button {
                            dismiss()
                        } label: {
                            Text("完成")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 22)
                                .frame(height: 42)
                                .background(Capsule().fill(theme.accent))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(.ultraThinMaterial)
                .overlay(alignment: .top) { DividerLine() }
            }
        }
    }

    private func channelRow(_ channel: NewsChannel) -> some View {
        let selected = settings.newsSources.contains(channel.id)
        return Button {
            if selected {
                settings.newsSources.removeAll { $0 == channel.id }
            } else {
                settings.newsSources.append(channel.id)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(selected ? theme.accent : theme.textTertiary)
                Text(channel.initials)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        LinearGradient(
                            colors: [theme.accent, theme.color(.airActionIndigo)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(channel.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(1)
                    Text(channel.isGoogleNews ? "Google News · \(channel.languageCode.uppercased())" : "新闻来源 · \(channel.languageCode.uppercased())")
                        .font(.system(size: 9))
                        .foregroundColor(theme.textTertiary)
                }
                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(selected ? theme.accent.opacity(0.07) : theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(selected ? theme.accent.opacity(0.3) : theme.separator.opacity(0.3), lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
    }
}
