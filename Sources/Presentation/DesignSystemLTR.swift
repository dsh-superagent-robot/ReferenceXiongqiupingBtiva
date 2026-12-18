// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct LTRBackgroundView: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    var body: some View {
        ZStack {
            themeLTR.colorLTR(.ltrBackgroundPure, schemeLTRValue: colorSchemeLTR)
            themeLTR.backgroundGradientLTR(schemeLTRValue: colorSchemeLTR).opacity(0.9)
            Circle()
                .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.12))
                .frame(width: 280, height: 280)
                .blur(radius: 60)
                .offset(x: 140, y: -260)
            Circle()
                .fill(themeLTR.colorLTR(.ltrActionPurple, schemeLTRValue: colorSchemeLTR).opacity(0.08))
                .frame(width: 220, height: 220)
                .blur(radius: 70)
                .offset(x: -160, y: 320)
        }
        .ignoresSafeArea()
    }
}

struct LTRGlassCardModifier: ViewModifier {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    var cornerLTR: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerLTR, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerLTR, style: .continuous)
                            .stroke(themeLTR.colorLTR(.ltrSeparator, schemeLTRValue: colorSchemeLTR).opacity(0.5), lineWidth: 0.6)
                    )
            )
    }
}

extension View {
    func ltrGlassCard(cornerLTR: CGFloat = 20) -> some View {
        modifier(LTRGlassCardModifier(cornerLTR: cornerLTR))
    }
}

struct LTRPrimaryButton: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let titleLTR: String
    var symbolLTR: String? = nil
    var isLoadingLTR: Bool = false
    var isEnabledLTR: Bool = true
    let actionLTR: () -> Void

    var body: some View {
        Button(action: actionLTR) {
            HStack(spacing: 8) {
                if isLoadingLTR {
                    ProgressView().tint(.white)
                } else if let symbolLTR {
                    Image(systemName: symbolLTR)
                }
                Text(titleLTR)
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            )
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .opacity(isEnabledLTR && !isLoadingLTR ? 1 : 0.5)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabledLTR || isLoadingLTR)
    }
}

struct LTRSecondaryButton: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let titleLTR: String
    var symbolLTR: String? = nil
    let actionLTR: () -> Void

    var body: some View {
        Button(action: actionLTR) {
            HStack(spacing: 8) {
                if let symbolLTR {
                    Image(systemName: symbolLTR)
                }
                Text(titleLTR)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .ltrGlassCard(cornerLTR: 22)
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct LTRSectionHeader: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let titleLTR: String
    var subtitleLTR: String? = nil
    var trailingLTR: String? = nil
    var trailingActionLTR: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text(titleLTR)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.primary)
                if let subtitleLTR {
                    Text(subtitleLTR)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let trailingLTR, let trailingActionLTR {
                Button(trailingLTR, action: trailingActionLTR)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            }
        }
    }
}

struct LTRChip: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let titleLTR: String
    var symbolLTR: String? = nil
    var selectedLTR: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if let symbolLTR {
                Image(systemName: symbolLTR).font(.system(size: 12, weight: .semibold))
            }
            Text(titleLTR).font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .foregroundStyle(selectedLTR ? .white : themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
        .background(
            Capsule()
                .fill(selectedLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR))
        )
    }
}

struct LTRSegmentedControl<T: Hashable>: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let optionsLTR: [T]
    let titleLTR: (T) -> String
    @Binding var selectionLTR: T

    var body: some View {
        HStack(spacing: 4) {
            ForEach(optionsLTR, id: \.self) { optionLTR in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selectionLTR = optionLTR }
                } label: {
                    Text(titleLTR(optionLTR))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(selectionLTR == optionLTR ? .white : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(selectionLTR == optionLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .clear)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR))
        )
    }
}

struct LTREmptyState: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let symbolLTR: String
    let titleLTR: String
    let messageLTR: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbolLTR)
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.7))
            Text(titleLTR)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.primary)
            Text(messageLTR)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
    }
}

struct LTRLoadingBanner: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let messageLTR: String

    var body: some View {
        HStack(spacing: 10) {
            ProgressView().tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            Text(messageLTR).font(.system(size: 13, weight: .medium)).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .ltrGlassCard(cornerLTR: 14)
    }
}

struct LTRInlineError: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let messageLTR: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR))
            Text(messageLTR)
                .font(.system(size: 13))
                .foregroundStyle(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR))
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(themeLTR.colorLTR(.ltrStatusError, schemeLTRValue: colorSchemeLTR).opacity(0.09))
        )
    }
}

struct LTRHUDView: View {
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let messageLTR: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
            Text(messageLTR).font(.system(size: 15, weight: .semibold))
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .padding(.horizontal, 24)
    }
}
