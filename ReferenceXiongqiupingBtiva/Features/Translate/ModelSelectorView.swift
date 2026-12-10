import SwiftUI

struct ModelSelectorView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var subscriptions = SubscriptionManager.shared
    @EnvironmentObject private var router: AppRouter
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                SheetHandle()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("翻译模型")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.textPrimary)
                        Text("标准模型始终可用；高级模型需要会员")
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
                .padding(.bottom, 12)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(TranslationModels.all) { model in
                            row(model)
                        }
                        AIElementsDisclaimer(text: "模型能力由本地引擎或后续接入的 AI 服务提供，结果可能存在偏差。")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 6)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
    }

    private func row(_ model: TranslationModelOption) -> some View {
        let selected = settings.translationModel == model.id
        let locked = model.isPremium && !subscriptions.isPremium
        return Button {
            if locked {
                dismiss()
                router.presentPaywall(
                    source: "model",
                    headline: "解锁\(model.title)",
                    message: "高级模型可生成更自然、更贴合语境的译文。"
                )
                return
            }
            settings.translationModel = model.id
            ToastCenter.shared.show("已切换到\(model.title)", icon: model.icon)
            dismiss()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: model.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(model.isPremium ? theme.color(.airActionPurple) : theme.accent)
                    .frame(width: 46, height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill((model.isPremium ? theme.color(.airActionPurple) : theme.accent).opacity(0.10))
                    )
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(model.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.textPrimary)
                        if model.isPremium {
                            Text("会员")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(theme.color(.airActionPurple)))
                        }
                    }
                    Text(model.subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(theme.textSecondary)
                }
                Spacer()
                Image(systemName: locked ? "lock.fill" : (selected ? "checkmark.circle.fill" : "circle"))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(selected ? theme.accent : theme.textTertiary)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? theme.accent.opacity(0.45) : theme.separator.opacity(0.4), lineWidth: selected ? 1.2 : 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}
