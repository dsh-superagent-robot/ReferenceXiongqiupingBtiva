// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct LTRPageHeader: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    let titleLTR: String
    var subtitleLTR: String? = nil
    var trailingSymbolLTR: String? = nil
    var trailingActionLTR: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Button {
                navigationLTR.popLTR()
            } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 16, weight: .bold))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("返回")

            VStack(alignment: .leading, spacing: 1) {
                Text(titleLTR)
                    .font(.system(size: 22, weight: .bold))
                    .lineLimit(1)
                if let subtitleLTR {
                    Text(subtitleLTR)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            if let trailingSymbolLTR, let trailingActionLTR {
                Button(action: trailingActionLTR) {
                    Image(systemName: trailingSymbolLTR)
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
    }
}

struct LTRPageContainer<Content: View>: View {
    let titleLTR: String
    var subtitleLTR: String? = nil
    @ViewBuilder var contentLTR: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: titleLTR, subtitleLTR: subtitleLTR)
            contentLTR()
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }
}
