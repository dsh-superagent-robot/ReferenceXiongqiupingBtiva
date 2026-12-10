import SwiftUI
import UIKit

struct ArticleView: View {
    let article: NewsArticle

    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showChinese = true
    @State private var shareItems: [Any] = []
    @State private var showShare = false

    private var title: String { showChinese ? article.translatedTitle : article.title }
    private var bodyText: String { showChinese ? article.translatedBody : article.body }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                topBar
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        headerImage
                        metaRow
                        Text(title)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                        HStack(spacing: 8) {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { showChinese.toggle() }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "character.book.closed")
                                    Text(showChinese ? "中文译文" : "英文原文")
                                    Image(systemName: "arrow.left.arrow.right")
                                        .font(.system(size: 9, weight: .bold))
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.accent)
                                .padding(.horizontal, 12)
                                .frame(height: 34)
                                .background(Capsule().fill(theme.accent.opacity(0.10)))
                            }
                            .buttonStyle(.plain)
                            Text(showChinese ? "原文为英文" : "已显示原文")
                                .font(.system(size: 10))
                                .foregroundColor(theme.textTertiary)
                            Spacer()
                            AIElementsDisclaimer(text: "译文由本地引擎生成，仅供参考。")
                        }
                        DividerLine()
                        Text(bodyText)
                            .font(.system(size: 16))
                            .foregroundColor(theme.textPrimary.opacity(0.9))
                            .lineSpacing(7)
                            .textSelection(.enabled)
                        Text(showChinese ? "— 原文 —" : "— 译文 —")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(theme.textTertiary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                        Text(showChinese ? article.body : article.translatedBody)
                            .font(.system(size: 14))
                            .foregroundColor(theme.textSecondary)
                            .lineSpacing(6)
                            .textSelection(.enabled)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 4)
                    .padding(.bottom, 40)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(theme.fieldBackground))
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 1) {
                Text(article.source)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                Text("新闻阅读")
                    .font(.system(size: 9))
                    .foregroundColor(theme.textTertiary)
            }
            Spacer()
            Button {
                shareItems = ["\(title)\n\n\(article.source)"]
                showShare = true
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(theme.fieldBackground))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var headerImage: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: UInt32(article.gradientStart, radix: 16) ?? 0x3A7BD5),
                         Color(hex: UInt32(article.gradientEnd, radix: 16) ?? 0x00D2FF)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle().fill(Color.white.opacity(0.10)).frame(width: 180, height: 180).offset(x: 130, y: -50)
            Image(systemName: article.imageSymbol)
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var metaRow: some View {
        HStack(spacing: 8) {
            Text(article.source)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(theme.accent)
            Text("·")
                .foregroundColor(theme.textTertiary)
            Text(article.publishedAt, style: .date)
                .font(.system(size: 11))
                .foregroundColor(theme.textTertiary)
            Text("·")
                .foregroundColor(theme.textTertiary)
            Text("双语")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(theme.textTertiary)
            Spacer()
        }
    }
}
