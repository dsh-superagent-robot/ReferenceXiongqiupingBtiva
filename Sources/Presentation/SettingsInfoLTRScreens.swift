// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit

struct SiriShortcutsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    private let shortcutsLTR: [(title: String, subtitle: String, symbol: String, phrase: String)] = [
        ("文本翻译", "输入或说出想翻译的内容", "character.bubble", "“用实时翻译翻译文字”"),
        ("相机翻译", "对准文字，拍照即译", "camera.viewfinder", "“用实时翻译拍译”"),
        ("对话翻译", "面对面双语交流", "person.2.wave.2", "“用实时翻译开始对话翻译”"),
        ("翻译历史", "查看历史与收藏", "clock.arrow.circlepath", "“查看实时翻译的历史”")
    ]

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "Siri 快捷指令", subtitleLTR: "对 Siri 说出短语即可唤起功能")
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(shortcutsLTR, id: \.title) { itemLTR in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: itemLTR.symbol)
                                .font(.system(size: 19, weight: .semibold))
                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                .frame(width: 42, height: 42)
                                .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                            VStack(alignment: .leading, spacing: 3) {
                                Text(itemLTR.title).font(.system(size: 15, weight: .semibold))
                                Text(itemLTR.subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
                                Text(itemLTR.phrase)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
                                    .padding(.top, 2)
                            }
                            Spacer()
                        }
                        .padding(15)
                        .ltrGlassCard(cornerLTR: 18)
                    }
                    LTRPrimaryButton(titleLTR: "打开快捷指令", symbolLTR: "square.2.layers.3d", actionLTR: {
                        if let urlLTR = URL(string: "shortcuts://") {
                            UIApplication.shared.open(urlLTR)
                        }
                    })
                    Text("也可以在“快捷指令” App 中搜索“实时翻译”，添加任意快捷指令到主屏幕或对 Siri 说出对应短语。")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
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
    }
}

struct DeviceDetailsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    private var deviceLTR: UIDevice { UIDevice.current }

    private var infoRowsLTR: [(title: String, value: String)] {
        [
            ("设备型号", deviceLTR.model),
            ("系统版本", "\(deviceLTR.systemName) \(deviceLTR.systemVersion)"),
            ("应用版本", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"),
            ("构建版本", Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"),
            ("应用标识", Bundle.main.bundleIdentifier ?? AppLTRConfiguration.appLTRIdentifier),
            ("支持设备", "iPhone 竖屏")
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "设备详情", subtitleLTR: "本机信息仅保存在本地")
            ScrollView {
                VStack(spacing: 12) {
                    VStack(spacing: 0) {
                        ForEach(Array(infoRowsLTR.enumerated()), id: \.offset) { pairLTR in
                            HStack {
                                Text(pairLTR.element.title)
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(pairLTR.element.value)
                                    .font(.system(size: 14, weight: .medium))
                                    .multilineTextAlignment(.trailing)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            if pairLTR.offset < infoRowsLTR.count - 1 {
                                Divider().padding(.leading, 16)
                            }
                        }
                    }
                    .ltrGlassCard(cornerLTR: 20)
                    Text("所有功能开箱即用，设备信息仅保存在本机，不会上传个人身份信息。")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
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
    }
}

struct PrivacyLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "条款与隐私", subtitleLTR: "了解你的数据如何被使用")
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    privacyBlockLTR(
                        titleLTR: "隐私政策",
                        symbolLTR: "hand.raised.fill",
                        bodyLTR: "翻译文本会发送至翻译服务以生成结果；历史记录与偏好仅保存在本机，不收集身份信息。",
                        actionLTR: "查看隐私政策",
                        urlLTR: AppLTRConfiguration.privacyLTRURL
                    )
                    privacyBlockLTR(
                        titleLTR: "服务条款",
                        symbolLTR: "doc.text.fill",
                        bodyLTR: "订阅服务由 App Store 提供并管理，可随时在系统设置中取消。",
                        actionLTR: "查看服务条款",
                        urlLTR: AppLTRConfiguration.termsLTRURL
                    )
                    privacyBlockLTR(
                        titleLTR: "权限说明",
                        symbolLTR: "checkmark.shield.fill",
                        bodyLTR: "相机用于拍照和实时翻译，麦克风与语音识别用于语音输入，相册用于选择待翻译图片。所有权限仅在你主动使用对应功能时请求。",
                        actionLTR: "前往系统设置",
                        urlLTR: URL(string: UIApplication.openSettingsURLString)!
                    )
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
    }

    private func privacyBlockLTR(
        titleLTR: String,
        symbolLTR: String,
        bodyLTR: String,
        actionLTR: String,
        urlLTR: URL
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: symbolLTR)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                Text(titleLTR).font(.system(size: 16, weight: .semibold))
            }
            Text(bodyLTR)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .lineSpacing(3)
            Button {
                UIApplication.shared.open(urlLTR)
            } label: {
                HStack(spacing: 5) {
                    Text(actionLTR)
                    Image(systemName: "arrow.up.right")
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ltrGlassCard(cornerLTR: 20)
    }
}

struct ModuleLTRWorkspace: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    private func routeForModuleLTR(_ idLTR: String) -> AppLTRRoute {
        switch idLTR {
        case "translations": return .translateLTR
        case "camera": return .cameraLTR
        case "voice": return .voiceLTR
        case "chat": return .chatLTR
        case "offline": return .offlineLTR
        default: return .homeLTR
        }
    }

    private var groupedModulesLTR: [(group: String, modules: [FeatureLTRAPI])] {
        let groupsLTR = ["核心功能", "智能能力", "工具"]
        return groupsLTR.map { groupLTR in
            (groupLTR, appLTR.modulesLTR.filter { $0.featureLTRGroup == groupLTR })
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "功能目录", subtitleLTR: "由微内核装配的独立功能模块")
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(groupedModulesLTR, id: \.group) { sectionLTR in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(sectionLTR.group)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)
                            ForEach(sectionLTR.modules, id: \.featureLTRIdentifier) { moduleLTR in
                                Button {
                                    navigationLTR.navigateLTR(routeForModuleLTR(moduleLTR.featureLTRIdentifier))
                                } label: {
                                    HStack(spacing: 13) {
                                        Image(systemName: moduleLTR.featureLTRSymbol)
                                            .font(.system(size: 19, weight: .semibold))
                                            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                            .frame(width: 44, height: 44)
                                            .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(moduleLTR.featureLTRTitle)
                                                .font(.system(size: 15, weight: .semibold))
                                            Text(moduleLTR.featureLTRSummary)
                                                .font(.system(size: 11))
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(moduleLTR.featureLTRIdentifier)
                                            .font(.system(size: 9, weight: .medium))
                                            .foregroundStyle(.secondary)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .background(themeLTR.colorLTR(.ltrQuaternaryFill, schemeLTRValue: colorSchemeLTR), in: Capsule())
                                    }
                                    .padding(14)
                                    .ltrGlassCard(cornerLTR: 18)
                                    .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("架构：微内核与静态功能模块")
                            .font(.system(size: 11, weight: .semibold))
                        Text("宿主按模块 ID 查找功能，重复装配会失败；每个模块拥有独立业务接口与状态，数据通过私有存储读写。")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .ltrGlassCard(cornerLTR: 16)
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
    }
}
