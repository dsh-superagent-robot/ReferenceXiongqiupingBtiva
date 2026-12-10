import SwiftUI
import UIKit

// MARK: - 背景

struct AppBackground: View {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some View {
        ZStack {
            theme.backgroundGradient
            Circle()
                .fill(theme.accent.opacity(theme.isDark ? 0.16 : 0.10))
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .offset(x: 170, y: -280)
            Circle()
                .fill(theme.color(.airActionIndigo).opacity(theme.isDark ? 0.12 : 0.07))
                .frame(width: 260, height: 260)
                .blur(radius: 90)
                .offset(x: -160, y: 360)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 卡片

struct CardBackground: ViewModifier {
    @ObservedObject private var theme = ThemeManager.shared
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(theme.cardBackground)
                    .shadow(color: Color.black.opacity(theme.isDark ? 0.35 : 0.05), radius: 18, x: 0, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(theme.separator.opacity(0.45), lineWidth: 0.7)
            )
    }
}

extension View {
    func cardStyle(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius, padding: padding))
    }

    func pageWidthLimit() -> some View {
        frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - 按钮

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct PrimaryActionButton: View {
    @ObservedObject private var theme = ThemeManager.shared
    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(.white)
                } else if let icon {
                    Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(theme.brandGradient)
                    .opacity(enabled ? 1 : 0.4)
            )
            .shadow(color: theme.accent.opacity(enabled ? 0.3 : 0), radius: 14, x: 0, y: 8)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!enabled || isLoading)
    }
}

struct GlassActionButton: View {
    @ObservedObject private var theme = ThemeManager.shared
    let title: String
    var icon: String? = nil
    var tint: Color? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 15, weight: .semibold))
                }
                Text(title).font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(tint ?? theme.textPrimary)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(
                Capsule(style: .continuous)
                    .fill(theme.fieldBackground)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(theme.separator.opacity(0.5), lineWidth: 0.7)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

struct CircleIconButton: View {
    @ObservedObject private var theme = ThemeManager.shared
    let icon: String
    var size: CGFloat = 44
    var tint: Color? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundColor(tint ?? theme.textPrimary)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(theme.fieldBackground)
                )
                .overlay(
                    Circle().stroke(theme.separator.opacity(0.45), lineWidth: 0.7)
                )
        }
        .buttonStyle(PressableButtonStyle())
    }
}

// MARK: - 顶部栏

struct PageHeader: View {
    @ObservedObject private var theme = ThemeManager.shared
    @EnvironmentObject private var router: AppRouter
    let title: String
    var subtitle: String? = nil
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            CircleIconButton(icon: "line.3.horizontal", size: 42) {
                router.isMenuOpen = true
            }
            .accessibilityIdentifier("menuButton")
            .accessibilityLabel("菜单")
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(theme.textPrimary)
                    .accessibilityIdentifier("pageTitle-\(title)")
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            if let trailing {
                trailing
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

struct SectionTitle: View {
    @ObservedObject private var theme = ThemeManager.shared
    let title: String
    var trailingText: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(theme.textPrimary)
            Spacer()
            if let trailingText {
                Button(action: { action?() }) {
                    HStack(spacing: 3) {
                        Text(trailingText)
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(theme.accent)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - 搜索

struct SearchField: View {
    @ObservedObject private var theme = ThemeManager.shared
    @Binding var text: String
    var placeholder: String
    var onSubmit: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(theme.textSecondary)
            TextField(placeholder, text: $text)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(theme.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .onSubmit { onSubmit?() }
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(theme.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.fieldBackground)
        )
    }
}

// MARK: - 空态

struct EmptyStateView: View {
    @ObservedObject private var theme = ThemeManager.shared
    let icon: String
    let title: String
    var message: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(theme.accent.opacity(0.10))
                    .frame(width: 84, height: 84)
                Image(systemName: icon)
                    .font(.system(size: 34, weight: .medium))
                    .foregroundColor(theme.accent)
            }
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .frame(height: 44)
                        .background(Capsule().fill(theme.accent))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 2)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 状态标签

struct StatusBadge: View {
    @ObservedObject private var theme = ThemeManager.shared
    let text: String
    var icon: String? = nil
    var color: Color? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon).font(.system(size: 10, weight: .bold))
            }
            Text(text).font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(color ?? theme.accent)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill((color ?? theme.accent).opacity(0.12)))
    }
}

// MARK: - 提示横幅

final class ToastCenter: ObservableObject {
    static let shared = ToastCenter()
    struct Toast: Identifiable, Equatable {
        let id = UUID()
        let text: String
        var icon: String = "checkmark.circle.fill"
        var color: Color = .green
    }

    @Published var current: Toast?
    private var task: Task<Void, Never>?

    func show(_ text: String, icon: String = "checkmark.circle.fill", color: Color = .green) {
        task?.cancel()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            current = Toast(text: text, icon: icon, color: color)
        }
        task = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.25)) { current = nil }
        }
    }
}

struct ToastOverlay: ViewModifier {
    @ObservedObject private var center = ToastCenter.shared
    @ObservedObject private var theme = ThemeManager.shared

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let toast = center.current {
                HStack(spacing: 9) {
                    Image(systemName: toast.icon)
                        .foregroundColor(toast.color)
                        .font(.system(size: 16, weight: .semibold))
                    Text(toast.text)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(2)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
                )
                .overlay(Capsule().stroke(theme.separator.opacity(0.5), lineWidth: 0.7))
                .padding(.top, 10)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(99)
            }
        }
    }
}

extension View {
    func toastOverlay() -> some View { modifier(ToastOverlay()) }
}

// MARK: - 分享面板

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - 通用小件

struct InfoRow: View {
    @ObservedObject private var theme = ThemeManager.shared
    let title: String
    let value: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.accent)
                    .frame(width: 22)
            }
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(theme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
    }
}

struct DividerLine: View {
    @ObservedObject private var theme = ThemeManager.shared
    var body: some View {
        Rectangle().fill(theme.separator.opacity(0.45)).frame(height: 0.7)
    }
}

struct SheetHandle: View {
    @ObservedObject private var theme = ThemeManager.shared
    var body: some View {
        Capsule()
            .fill(theme.textTertiary.opacity(0.5))
            .frame(width: 38, height: 5)
            .padding(.top, 8)
            .padding(.bottom, 6)
    }
}

struct PillSegmentedControl: View {
    @ObservedObject private var theme = ThemeManager.shared
    let items: [String]
    @Binding var selected: Int
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        selected = index
                    }
                } label: {
                    Text(item)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selected == index ? theme.textPrimary : theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background {
                            if selected == index {
                                Capsule()
                                    .fill(theme.cardBackground)
                                    .shadow(color: .black.opacity(0.08), radius: 5, x: 0, y: 2)
                                    .matchedGeometryEffect(id: "segment", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Capsule().fill(theme.fieldBackground))
    }
}

struct LoadingPulse: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var animate = false

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(theme.accent)
                    .frame(width: 7, height: 7)
                    .opacity(animate ? 1 : 0.25)
                    .scaleEffect(animate ? 1 : 0.78)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.16),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
    }
}

struct CounterBadge: View {
    @ObservedObject private var theme = ThemeManager.shared
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(.white)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Capsule().fill(theme.accent))
    }
}
