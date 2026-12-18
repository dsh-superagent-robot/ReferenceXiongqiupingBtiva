// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI

struct LanguageSettingsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var sourceCodeLTR = UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "auto"
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en"
    @State private var aiVoicesLTR = UserDefaults.standard.object(forKey: "isAiVoicesEnabled") as? Bool ?? true
    @State private var showSourcePickerLTR = false
    @State private var showTargetPickerLTR = false

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "翻译语言", subtitleLTR: "设置默认的源语言与目标语言")
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 0) {
                        languageRowLTR(
                            titleLTR: "源语言",
                            languageLTR: LanguageLTRCatalog.normalizedSourceLTR(sourceCodeLTR)
                        ) {
                            showSourcePickerLTR = true
                        }
                        Divider().padding(.leading, 16)
                        languageRowLTR(
                            titleLTR: "目标语言",
                            languageLTR: LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
                        ) {
                            showTargetPickerLTR = true
                        }
                    }
                    .ltrGlassCard(cornerLTR: 20)

                    Button {
                        swapLTR()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "arrow.left.arrow.right")
                            Text("交换源语言与目标语言")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .ltrGlassCard(cornerLTR: 22)
                        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "speaker.wave.2")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("AI 语音")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("朗读译文时使用更自然的语音")
                                    .font(.system(size: 10))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: $aiVoicesLTR)
                                .labelsHidden()
                                .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                .onChange(of: aiVoicesLTR) { newValueLTR in
                                    UserDefaults.standard.set(newValueLTR, forKey: "isAiVoicesEnabled")
                                }
                        }
                    }
                    .padding(15)
                    .ltrGlassCard(cornerLTR: 20)

                    LTREmptyState(
                        symbolLTR: "globe.asia.australia",
                        titleLTR: "支持 36 种常用语言",
                        messageLTR: "在线翻译支持自动检测；离线翻译需要先下载对应语言包。"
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
        .sheet(isPresented: $showSourcePickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择源语言",
                optionsLTR: LanguageLTRCatalog.sourceOptionsLTR,
                selectedCodeLTR: sourceCodeLTR
            ) { languageLTR in
                sourceCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
            }
        }
        .sheet(isPresented: $showTargetPickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择目标语言",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
            }
        }
    }

    private func languageRowLTR(titleLTR: String, languageLTR: LanguageLTR, actionLTR: @escaping () -> Void) -> some View {
        Button(action: actionLTR) {
            HStack(spacing: 12) {
                Text(languageLTR.langLTRFlag).font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(titleLTR)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(languageLTR.langLTRName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.primary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func swapLTR() {
        if sourceCodeLTR == "auto" {
            sourceCodeLTR = targetCodeLTR
            targetCodeLTR = "en"
        } else {
            let temporaryLTR = sourceCodeLTR
            sourceCodeLTR = targetCodeLTR
            targetCodeLTR = temporaryLTR
        }
        UserDefaults.standard.set(sourceCodeLTR, forKey: "ltrSourceLanguage")
        UserDefaults.standard.set(targetCodeLTR, forKey: "ltrTargetLanguage")
    }
}

struct ModelSettingsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var selectedModelLTR = TranslationLTRModel(rawValue: UserDefaults.standard.string(forKey: "translationModel") ?? "") ?? .defaultLTRModel

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "翻译模型", subtitleLTR: "选择适合你的翻译引擎")
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(TranslationLTRModel.allCases) { modelLTR in
                        Button {
                            if modelLTR.modelLTRIsPremium && !membershipLTR.isProLTR {
                                membershipLTR.requestEntitlementLTR(sourceLTRValue: "model") {
                                    selectedModelLTR = modelLTR
                                    UserDefaults.standard.set(modelLTR.rawValue, forKey: "translationModel")
                                }
                                return
                            }
                            selectedModelLTR = modelLTR
                            UserDefaults.standard.set(modelLTR.rawValue, forKey: "translationModel")
                        } label: {
                            HStack(spacing: 13) {
                                Image(systemName: modelLTR.modelLTRSymbol)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                    .frame(width: 46, height: 46)
                                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Circle())
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(modelLTR.modelLTRTitle)
                                            .font(.system(size: 16, weight: .semibold))
                                        if modelLTR.modelLTRIsPremium {
                                            Text("高级")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 5)
                                                .padding(.vertical, 2)
                                                .background(themeLTR.colorLTR(.ltrActionOrange, schemeLTRValue: colorSchemeLTR), in: Capsule())
                                        }
                                    }
                                    Text(modelLTR.modelLTRSummary)
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedModelLTR == modelLTR {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                                } else if modelLTR.modelLTRIsPremium && !membershipLTR.isProLTR {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(15)
                            .ltrGlassCard(cornerLTR: 18)
                            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    Text("默认在线引擎为火山引擎，模型列表已按产品规则筛选。")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .padding(.top, 6)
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

struct ThemeSettingsLTRScreen: View {
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var appearanceLTR: LTRAppearanceMode = .systemLTR

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "主题与外观", subtitleLTR: "选择你喜欢的色彩风格")
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("主题")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        HStack(spacing: 12) {
                            ForEach(LTRThemeID.allCases) { themeLTRValue in
                                themeCardLTR(themeLTRValue)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("外观模式")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        LTRSegmentedControl(
                            optionsLTR: LTRAppearanceMode.allCases,
                            titleLTR: { $0.appearanceLTRTitle },
                            selectionLTR: $appearanceLTR
                        )
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("预览")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("实时翻译")
                                    .font(.system(size: 18, weight: .bold))
                                Spacer()
                                Text("你好 → Hello")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: effectiveSchemeLTR))
                            }
                            Text("今天想翻译什么？")
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                            LTRPrimaryButton(titleLTR: "翻译", actionLTR: {})
                        }
                        .padding(16)
                        .ltrGlassCard(cornerLTR: 20)
                    }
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
        .onAppear {
            appearanceLTR = themeLTR.appearanceLTRMode
        }
        .onChange(of: appearanceLTR) { newValueLTR in
            themeLTR.selectLTR(appearanceLTRValue: newValueLTR)
        }
    }

    private var effectiveSchemeLTR: ColorScheme {
        switch appearanceLTR {
        case .lightLTR: return .light
        case .darkLTR: return .dark
        case .systemLTR: return colorSchemeLTR
        }
    }

    private func themeCardLTR(_ themeLTRValue: LTRThemeID) -> some View {
        let selectedLTR = themeLTR.themeLTRID == themeLTRValue
        return Button {
            themeLTR.selectLTR(themeLTRValue: themeLTRValue)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 5) {
                    Circle().fill(themeLTRValue == .defaultLTR ? Color(red: 0, green: 0.478, blue: 1) : Color(red: 1, green: 0.55, blue: 0.16)).frame(width: 20, height: 20)
                    Circle().fill(themeLTRValue == .defaultLTR ? Color(red: 0.38, green: 0.33, blue: 0.96) : Color(red: 1, green: 0.78, blue: 0.3)).frame(width: 20, height: 20)
                    Circle().fill(themeLTRValue == .defaultLTR ? Color(red: 0.2, green: 0.82, blue: 0.35) : Color(red: 0.9, green: 0.4, blue: 0.2)).frame(width: 20, height: 20)
                    Spacer()
                    if selectedLTR {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: effectiveSchemeLTR))
                    }
                }
                Text(themeLTRValue.themeLTRTitle)
                    .font(.system(size: 14, weight: .semibold))
                Text(themeLTRValue.themeLTRSubtitle)
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .ltrGlassCard(cornerLTR: 18)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selectedLTR ? themeLTR.colorLTR(.ltrAction, schemeLTRValue: effectiveSchemeLTR) : .clear, lineWidth: 2)
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
