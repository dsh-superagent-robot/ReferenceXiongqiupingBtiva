// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct SidebarLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    private let primaryItemsLTR: [SidebarLTRItem] = [.homeLTR, .translateLTR, .cameraLTR, .chatLTR, .historyLTR]
    private let toolItemsLTR: [SidebarLTRItem] = [.voiceLTR, .conversationLTR, .arLTR, .offlineLTR, .moduleCatalogLTR]
    private let moreItemsLTR: [SidebarLTRItem] = [.membershipLTR, .settingsLTR]

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(.regularMaterial).ignoresSafeArea()
            LinearGradient(
                colors: [
                    themeLTR.colorLTR(.ltrBackgroundPure, schemeLTRValue: colorSchemeLTR).opacity(0.4),
                    themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                headerLTR
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        sectionLTR(titleLTR: "主要", itemsLTR: primaryItemsLTR)
                        sectionLTR(titleLTR: "工具", itemsLTR: toolItemsLTR)
                        sectionLTR(titleLTR: "更多", itemsLTR: moreItemsLTR)
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
                footerLTR
            }
            .padding(.top, 8)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var headerLTR: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR),
                                themeLTR.colorLTR(.ltrActionIndigo, schemeLTRValue: colorSchemeLTR)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "character.bubble.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text("实时翻译")
                    .font(.system(size: 18, weight: .bold))
                Text(membershipLTR.isProLTR ? "会员已开通" : "免费版")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                navigationLTR.closeSidebarLTR()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭菜单")
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    private func sectionLTR(titleLTR: String, itemsLTR: [SidebarLTRItem]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titleLTR)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 12)
                .padding(.bottom, 4)
            ForEach(itemsLTR) { itemLTR in
                Button {
                    navigationLTR.selectSidebarLTR(itemLTR)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: itemLTR.symbolLTR)
                            .font(.system(size: 16, weight: .semibold))
                            .frame(width: 24)
                        Text(itemLTR.titleLTR)
                            .font(.system(size: 15, weight: navigationLTR.selectedLTR == itemLTR ? .semibold : .regular))
                        Spacer()
                        if itemLTR == .membershipLTR && !membershipLTR.isProLTR {
                            Text("升级")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR), in: Capsule())
                        }
                    }
                    .foregroundStyle(navigationLTR.selectedLTR == itemLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(navigationLTR.selectedLTR == itemLTR ? themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR) : .clear)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var footerLTR: some View {
        HStack {
            Text("实时翻译 v1.0.0")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                navigationLTR.navigateLTR(.privacyLTR)
            } label: {
                Text("隐私与条款")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }
}
