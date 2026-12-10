import SwiftUI

struct HomeView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var store = TranslationStore.shared
    @ObservedObject private var subscriptions = SubscriptionManager.shared
    @EnvironmentObject private var router: AppRouter

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "早上好"
        case 11..<14: return "中午好"
        case 14..<18: return "下午好"
        default: return "晚上好"
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                PageHeader(
                    title: "实时翻译",
                    subtitle: "文本 · 相机 · 语音 · AR",
                    trailing: AnyView(
                        Button {
                            router.presentPaywall(
                                source: "home",
                                headline: subscriptions.isPremium ? "会员权益已生效" : "解锁全部翻译能力",
                                message: "无限 AI 对话、语境信息与写作工具。"
                            )
                        } label: {
                            Image(systemName: subscriptions.isPremium ? "crown.fill" : "crown")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(theme.accent)
                                .frame(width: 42, height: 42)
                                .background(Circle().fill(theme.accent.opacity(0.12)))
                        }
                        .buttonStyle(PressableButtonStyle())
                    )
                )

                heroCard
                    .padding(.horizontal, 20)

                quickActions
                    .padding(.horizontal, 20)

                if !store.records.isEmpty {
                    recentSection
                        .padding(.horizontal, 20)
                }

                newsCard
                    .padding(.horizontal, 20)

                localEngineNote
                    .padding(.horizontal, 20)
                    .padding(.bottom, 34)
            }
            .padding(.top, 2)
            .pageWidthLimit()
        }
    }

    // MARK: - Hero

    private var heroCard: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [theme.color(.airAction), theme.color(.airActionIndigo)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 220, height: 220)
                .blur(radius: 10)
                .offset(x: 210, y: -100)
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 150, height: 150)
                .offset(x: 130, y: 90)

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 7) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11, weight: .bold))
                    Text("本地优先 · 离线可用")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.18)))

                Text("\(greeting)，\n想翻译点什么？")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                    .lineSpacing(3)
                    .padding(.top, 14)

                Text("把文字、图片、语音和眼前的画面，\n变成你熟悉的语言。")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.82))
                    .lineSpacing(4)
                    .padding(.top, 8)

                HStack(spacing: 10) {
                    Button {
                        router.open(.translate)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "character.bubble.fill")
                            Text("开始翻译")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.color(.airAction))
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(Capsule().fill(Color.white))
                    }
                    .buttonStyle(PressableButtonStyle())

                    Button {
                        router.open(.camera)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "camera.fill")
                            Text("拍照")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(Capsule().fill(Color.white.opacity(0.18)))
                        .overlay(Capsule().stroke(Color.white.opacity(0.34), lineWidth: 0.8))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.top, 20)
            }
            .padding(22)
        }
        .frame(height: 290)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: theme.color(.airAction).opacity(0.28), radius: 22, x: 0, y: 14)
    }

    // MARK: - 快捷入口

    private var quickActions: some View {
        VStack(spacing: 12) {
            SectionTitle(title: "翻译工具", trailingText: "全部功能") {
                router.open(.settings)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                quickAction(
                    icon: "text.alignleft",
                    title: "文本翻译",
                    detail: "输入或粘贴文字",
                    tint: theme.color(.airAction),
                    identifier: "home-translate",
                    action: { router.open(.translate) }
                )
                quickAction(
                    icon: "camera.fill",
                    title: "拍照翻译",
                    detail: "取景、相册与裁剪",
                    tint: theme.color(.airActionGreen),
                    identifier: "home-camera",
                    action: { router.open(.camera) }
                )
                quickAction(
                    icon: "waveform",
                    title: "语音翻译",
                    detail: "说完即译，自动朗读",
                    tint: theme.color(.airActionOrange),
                    identifier: "home-voice",
                    action: {
                        router.open(.translate)
                        router.translateAutoStartVoice = true
                    }
                )
                quickAction(
                    icon: "bubble.left.and.bubble.right.fill",
                    title: "对话翻译",
                    detail: "双向交流，面对面对话",
                    tint: theme.color(.airActionIndigo),
                    identifier: "home-conversation",
                    action: { router.open(.conversation) }
                )
                quickAction(
                    icon: "arkit",
                    title: "AR 翻译",
                    detail: "对准画面，即时识别",
                    tint: theme.color(.airActionPurple),
                    identifier: "home-ar",
                    action: { router.open(.ar) }
                )
                quickAction(
                    icon: "sparkles",
                    title: "AI 助手",
                    detail: "提问、改写与翻译",
                    tint: theme.color(.airActionRed),
                    identifier: "home-chat",
                    action: { router.open(.chat) }
                )
            }
        }
    }

    private func quickAction(icon: String, title: String, detail: String, tint: Color, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(tint)
                        .frame(width: 42, height: 42)
                        .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(tint.opacity(0.12)))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(theme.textTertiary)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                    Text(detail)
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
            )
            .shadow(color: .black.opacity(theme.isDark ? 0.3 : 0.04), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityIdentifier(identifier)
    }

    // MARK: - 最近记录

    private var recentSection: some View {
        VStack(spacing: 10) {
            SectionTitle(title: "最近翻译", trailingText: "查看历史") {
                router.open(.history)
            }
            VStack(spacing: 0) {
                ForEach(Array(store.recent.prefix(3).enumerated()), id: \.element.id) { index, record in
                    Button {
                        router.openReading(recordID: record.id)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: record.source.icon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.accent)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(theme.accent.opacity(0.10)))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(record.sourceText)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(theme.textPrimary)
                                    .lineLimit(1)
                                Text(record.targetText)
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(record.targetLanguageName)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(theme.textTertiary)
                                Text(record.dateCreate, style: .time)
                                    .font(.system(size: 10))
                                    .foregroundColor(theme.textTertiary)
                            }
                        }
                        .padding(.vertical, 11)
                    }
                    .buttonStyle(.plain)
                    if index < min(store.recent.count, 3) - 1 {
                        DividerLine().padding(.leading, 46)
                    }
                }
            }
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
            )
        }
    }

    // MARK: - 新闻

    private var newsCard: some View {
        VStack(spacing: 10) {
            SectionTitle(title: "今日阅读", trailingText: "打开新闻") {
                router.open(.news)
            }
            Button {
                router.open(.news)
            } label: {
                let article = NewsSeed.articles[0]
                HStack(spacing: 14) {
                    ZStack {
                        LinearGradient(
                            colors: [Color(hex: 0x3A7BD5), Color(hex: 0x00D2FF)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        Image(systemName: article.imageSymbol)
                            .font(.system(size: 26, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: 86, height: 86)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(article.translatedTitle)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)
                        HStack(spacing: 6) {
                            Text(article.source)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(theme.textSecondary)
                            Circle().fill(theme.textTertiary).frame(width: 3, height: 3)
                            Text("双语阅读")
                                .font(.system(size: 11))
                                .foregroundColor(theme.textTertiary)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(theme.cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(theme.separator.opacity(0.4), lineWidth: 0.7)
                )
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    private var localEngineNote: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(theme.success)
            VStack(alignment: .leading, spacing: 2) {
                Text("本地优先，隐私更安心")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.textSecondary)
                Text("常用表达无需联网即可翻译；云端能力接入后会自动优先使用云端结果。")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textTertiary)
                    .lineSpacing(2)
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.success.opacity(0.07))
        )
    }
}
