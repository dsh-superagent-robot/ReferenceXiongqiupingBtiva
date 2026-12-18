// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct IconSettingsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var selectedIconLTR = UserDefaults.standard.string(forKey: "ltrAlternateIcon") ?? "Default"
    @State private var errorMessageLTR: String?

    private let iconsLTR: [(id: String, title: String, preview: String)] = [
        ("Default", "默认", "IconPreview-Default"),
        ("AppIcon-Amber", "琥珀", "IconPreview-Amber"),
        ("AppIcon-CoralPink", "珊瑚粉", "IconPreview-CoralPink"),
        ("AppIcon-Cyan", "青色", "IconPreview-Cyan"),
        ("AppIcon-DarkGray", "深灰", "IconPreview-DarkGray"),
        ("AppIcon-Emerald", "翡翠", "IconPreview-Emerald"),
        ("AppIcon-Gold", "金色", "IconPreview-Gold"),
        ("AppIcon-Indigo", "靛蓝", "IconPreview-Indigo"),
        ("AppIcon-Lavender", "薰衣草", "IconPreview-Lavender"),
        ("AppIcon-LightGreen", "浅绿", "IconPreview-LightGreen"),
        ("AppIcon-Lime", "青柠", "IconPreview-Lime"),
        ("AppIcon-Midnight", "午夜", "IconPreview-Midnight"),
        ("AppIcon-Pink", "粉色", "IconPreview-Pink"),
        ("AppIcon-Pride", "彩虹", "IconPreview-Pride"),
        ("AppIcon-Purple", "紫色", "IconPreview-Purple"),
        ("AppIcon-Ruby", "红宝石", "IconPreview-Ruby"),
        ("AppIcon-Sunset", "日落", "IconPreview-Sunset"),
        ("AppIcon-Tangerine", "橘橙", "IconPreview-Tangerine"),
        ("AppIcon-Trans", "跨性别", "IconPreview-Trans"),
        ("AppIcon-Turquoise", "绿松石", "IconPreview-Turquoise")
    ]

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "应用图标", subtitleLTR: "选择你喜欢的图标样式")
            ScrollView {
                VStack(spacing: 12) {
                    if !UIApplication.shared.supportsAlternateIcons {
                        LTRInlineError(messageLTR: "当前设备或系统不支持更换应用图标")
                    }
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                        ForEach(iconsLTR, id: \.id) { iconLTR in
                            Button {
                                selectIconLTR(iconLTR.id)
                            } label: {
                                VStack(spacing: 7) {
                                    ZStack(alignment: .bottomTrailing) {
                                        Image(iconLTR.preview)
                                            .resizable()
                                            .aspectRatio(1, contentMode: .fill)
                                            .frame(width: 82, height: 82)
                                            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 19, style: .continuous)
                                                    .stroke(selectedIconLTR == iconLTR.id ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR) : .clear, lineWidth: 2.5)
                                            )
                                            .shadow(color: .black.opacity(0.12), radius: 7, y: 3)
                                        if selectedIconLTR == iconLTR.id {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 17))
                                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                                .background(Circle().fill(.white))
                                                .offset(x: 4, y: 4)
                                        }
                                    }
                                    Text(iconLTR.title)
                                        .font(.system(size: 11, weight: selectedIconLTR == iconLTR.id ? .semibold : .regular))
                                        .foregroundStyle(.primary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text("更换图标不会影响你的翻译记录与会员权益。")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .alert("提示", isPresented: Binding(
            get: { errorMessageLTR != nil },
            set: { if !$0 { errorMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessageLTR ?? "")
        }
    }

    private func selectIconLTR(_ idLTR: String) {
        let alternateLTR = idLTR == "Default" ? nil : idLTR
        guard UIApplication.shared.supportsAlternateIcons else {
            errorMessageLTR = "当前设备或系统不支持更换应用图标"
            return
        }
        UIApplication.shared.setAlternateIconName(alternateLTR) { errorLTR in
            Task { @MainActor in
                if let errorLTR {
                    errorMessageLTR = "更换图标失败：\(errorLTR.localizedDescription)"
                } else {
                    selectedIconLTR = idLTR
                    UserDefaults.standard.set(idLTR, forKey: "ltrAlternateIcon")
                }
            }
        }
    }
}
