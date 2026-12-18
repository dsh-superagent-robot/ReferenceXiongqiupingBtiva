// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit
import StoreKit

struct SettingsLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var subscriptionLTR: SubscriptionLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var aiContextLTR = UserDefaults.standard.object(forKey: "isAiContextualizationEnabled") as? Bool ?? true
    @State private var aiTransliterationLTR = UserDefaults.standard.object(forKey: "isAiTransliterationEnabled") as? Bool ?? true
    @State private var aiVoiceLTR = UserDefaults.standard.object(forKey: "isAiVoicesEnabled") as? Bool ?? true
    @State private var transliterationLTR = UserDefaults.standard.bool(forKey: "transliteration")
    @State private var soundEffectsLTR = UserDefaults.standard.object(forKey: "soundEffects") as? Bool ?? true
    @State private var showClearHistoryLTR = false
    @State private var sharePayloadLTR: SharePayloadLTR?
    @State private var alertMessageLTR: String?

    var body: some View {
        VStack(spacing: 0) {
            LTRPageHeader(titleLTR: "设置", subtitleLTR: "个性化你的翻译体验")
            List {
                sectionTranslationLTR
                sectionAILTR
                sectionExperienceLTR
                sectionDataLTR
                sectionSupportLTR
                sectionAboutLTR
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .confirmationDialog("清空历史记录？", isPresented: $showClearHistoryLTR, titleVisibility: .visible) {
            Button("清空", role: .destructive) { clearHistoryLTR() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("历史记录将被删除，收藏的译文会保留。")
        }
        .sheet(item: $sharePayloadLTR) { payloadLTR in
            ShareSheetLTR(itemsLTR: payloadLTR.itemsLTR)
        }
        .alert("提示", isPresented: Binding(
            get: { alertMessageLTR != nil },
            set: { if !$0 { alertMessageLTR = nil } }
        )) {
            Button("好", role: .cancel) {}
        } message: {
            Text(alertMessageLTR ?? "")
        }
    }

    private var sectionTranslationLTR: some View {
        Section("翻译") {
            NavigationLink(value: AppLTRRoute.languageLTR) {
                settingsRowLTR("翻译语言", symbolLTR: "globe", detailLTR: "\(LanguageLTRCatalog.normalizedSourceLTR(UserDefaults.standard.string(forKey: "ltrSourceLanguage") ?? "auto").langLTRName) → \(LanguageLTRCatalog.normalizedTargetLTR(UserDefaults.standard.string(forKey: "ltrTargetLanguage") ?? "en").langLTRName)")
            }
            NavigationLink(value: AppLTRRoute.modelLTR) {
                settingsRowLTR("翻译模型", symbolLTR: "cpu", detailLTR: (TranslationLTRModel(rawValue: UserDefaults.standard.string(forKey: "translationModel") ?? "") ?? .defaultLTRModel).modelLTRTitle)
            }
            NavigationLink(value: AppLTRRoute.offlineLTR) {
                settingsRowLTR("离线语言包", symbolLTR: "arrow.down.circle", detailLTR: "无网络也能翻译")
            }
        }
    }

    private var sectionAILTR: some View {
        Section("AI 设置") {
            Toggle(isOn: $aiContextLTR) {
                settingsRowLTR("AI 语境信息", symbolLTR: "text.book.closed", detailLTR: "显示含义、词典、例句等")
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .onChange(of: aiContextLTR) { valueLTR in
                UserDefaults.standard.set(valueLTR, forKey: "isAiContextualizationEnabled")
            }
            Toggle(isOn: $aiTransliterationLTR) {
                settingsRowLTR("AI 音译", symbolLTR: "textformat.abc", detailLTR: "用读音帮助你开口")
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .onChange(of: aiTransliterationLTR) { valueLTR in
                UserDefaults.standard.set(valueLTR, forKey: "isAiTransliterationEnabled")
                if valueLTR && !transliterationLTR {
                    transliterationLTR = true
                    UserDefaults.standard.set(true, forKey: "transliteration")
                }
            }
            Toggle(isOn: $transliterationLTR) {
                settingsRowLTR("普通音译", symbolLTR: "character.cursor.ibeam", detailLTR: "翻译后显示读音")
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .onChange(of: transliterationLTR) { valueLTR in
                UserDefaults.standard.set(valueLTR, forKey: "transliteration")
                if !valueLTR && aiTransliterationLTR {
                    aiTransliterationLTR = false
                    UserDefaults.standard.set(false, forKey: "isAiTransliterationEnabled")
                }
            }
            Toggle(isOn: $aiVoiceLTR) {
                settingsRowLTR("AI 语音", symbolLTR: "speaker.wave.2", detailLTR: "朗读译文时使用 AI 语音")
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .onChange(of: aiVoiceLTR) { valueLTR in
                UserDefaults.standard.set(valueLTR, forKey: "isAiVoicesEnabled")
            }
        }
    }

    private var sectionExperienceLTR: some View {
        Section("体验") {
            Toggle(isOn: $soundEffectsLTR) {
                settingsRowLTR("音效", symbolLTR: "speaker.wave.1", detailLTR: "操作时播放轻提示音")
            }
            .tint(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
            .onChange(of: soundEffectsLTR) { valueLTR in
                UserDefaults.standard.set(valueLTR, forKey: "soundEffects")
                NotificationCenter.default.post(name: UserDefaults.didChangeNotification, object: nil)
            }
            NavigationLink(value: AppLTRRoute.themeLTR) {
                settingsRowLTR("主题与外观", symbolLTR: "paintpalette", detailLTR: themeLTR.themeLTRID.themeLTRTitle)
            }
            NavigationLink(value: AppLTRRoute.iconLTR) {
                settingsRowLTR("应用图标", symbolLTR: "app.badge", detailLTR: "更换桌面图标样式")
            }
        }
    }

    private var sectionDataLTR: some View {
        Section("数据") {
            NavigationLink(value: AppLTRRoute.historyLTR) {
                settingsRowLTR("历史与收藏", symbolLTR: "clock.arrow.circlepath", detailLTR: "查看全部记录")
            }
            Button {
                exportAllLTR()
            } label: {
                settingsRowLTR("导出全部", symbolLTR: "square.and.arrow.up", detailLTR: "导出为 PDF")
            }
            .buttonStyle(.plain)
            Button(role: .destructive) {
                showClearHistoryLTR = true
            } label: {
                settingsRowLTR("清空历史", symbolLTR: "trash", detailLTR: "收藏会保留")
            }
            .buttonStyle(.plain)
        }
    }

    private var sectionSupportLTR: some View {
        Section("支持") {
            NavigationLink(value: AppLTRRoute.membershipLTR) {
                settingsRowLTR("会员中心", symbolLTR: "crown", detailLTR: membershipLTR.isProLTR ? "已开通" : "解锁无限能力")
            }
            Button {
                Task {
                    let restoredLTR = await subscriptionLTR.restoreLTR()
                    membershipLTR.syncProLTR(restoredLTR)
                    if !restoredLTR {
                        alertMessageLTR = subscriptionLTR.errorMessageLTR ?? "没有找到可恢复的订阅"
                    } else {
                        alertMessageLTR = "订阅已恢复"
                    }
                }
            } label: {
                settingsRowLTR("恢复购买", symbolLTR: "arrow.clockwise", detailLTR: "找回已购买的订阅")
            }
            .buttonStyle(.plain)
            NavigationLink(value: AppLTRRoute.sharePlayLTR) {
                settingsRowLTR("通话翻译", symbolLTR: "shareplay", detailLTR: "SharePlay 共享实时译文")
            }
            NavigationLink(value: AppLTRRoute.siriLTR) {
                settingsRowLTR("Siri 快捷指令", symbolLTR: "square.2.layers.3d", detailLTR: "用语音直接开始翻译")
            }
            NavigationLink(value: AppLTRRoute.privacyLTR) {
                settingsRowLTR("条款与隐私", symbolLTR: "hand.raised", detailLTR: "了解数据如何被使用")
            }
            NavigationLink(value: AppLTRRoute.deviceLTR) {
                settingsRowLTR("设备详情", symbolLTR: "iphone", detailLTR: "本机信息")
            }
            Button {
                sharePayloadLTR = SharePayloadLTR(itemsLTR: [AppLTRConfiguration.shareLTRURL])
            } label: {
                settingsRowLTR("分享 App", symbolLTR: "square.and.arrow.up", detailLTR: "推荐给朋友")
            }
            .buttonStyle(.plain)
            Button {
                requestReviewLTR()
            } label: {
                settingsRowLTR("评分", symbolLTR: "star", detailLTR: "喜欢的话给个好评")
            }
            .buttonStyle(.plain)
        }
    }

    private var sectionAboutLTR: some View {
        Section {
            HStack {
                Spacer()
                VStack(spacing: 4) {
                    Text("实时翻译")
                        .font(.system(size: 13, weight: .semibold))
                    Text("版本 1.0.0 · 开箱即用")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .listRowBackground(Color.clear)
        }
    }

    private func settingsRowLTR(_ titleLTR: String, symbolLTR: String, detailLTR: String? = nil) -> some View {
        HStack(spacing: 11) {
            Image(systemName: symbolLTR)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 1) {
                Text(titleLTR)
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                if let detailLTR {
                    Text(detailLTR)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func exportAllLTR() {
        Task {
            do {
                let snapshotLTR = try await appLTR.translationsFeatureLTR.loadLTROverview()
                let recordsLTR = EditLTRRules.sortedLTROverview(snapshotLTR)
                guard !recordsLTR.isEmpty else {
                    await MainActor.run { alertMessageLTR = "当前没有可导出的翻译记录" }
                    return
                }
                let urlLTR = try PDFLTRExporter.exportLTR(
                    groupLTRValue: PDFTranslationGroupLTR(
                        languagePairTitleLTR: "实时翻译记录",
                        pdfTranslationsLTR: recordsLTR.map(\.recordLTRSourceText),
                        sourceTextLTR: recordsLTR.map(\.recordLTRSourceText),
                        targetTextLTR: recordsLTR.map(\.recordLTRTargetText)
                    ),
                    titleLTRValue: "实时翻译记录"
                )
                await MainActor.run { sharePayloadLTR = SharePayloadLTR(itemsLTR: [urlLTR]) }
            } catch {
                await MainActor.run { alertMessageLTR = "导出失败，请稍后重试" }
            }
        }
    }

    private func clearHistoryLTR() {
        Task {
            do {
                try await appLTR.clearHistoryLTR()
                await MainActor.run { alertMessageLTR = "历史记录已清空" }
            } catch {
                await MainActor.run { alertMessageLTR = "清空失败，请稍后重试" }
            }
        }
    }

    private func requestReviewLTR() {
        if let sceneLTR = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: sceneLTR)
        }
    }
}
