// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import UIKit
import PhotosUI
import CoreImage
import AVFoundation

struct CameraImageLTR: Identifiable {
    let id = UUID()
    let imageLTR: UIImage
    let fromLibraryLTR: Bool
}

struct CameraLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR
    @Environment(\.scenePhase) private var scenePhaseLTR

    @StateObject private var cameraLTR = CameraLTRController()
    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrCameraTargetLanguage") ?? "en"
    @State private var showTargetPickerLTR = false
    @State private var cropImageLTR: CameraImageLTR?
    @State private var pickerItemLTR: PhotosPickerItem?
    @State private var isCapturingLTR = false
    @State private var shutterPulseLTR = false
    @State private var overlayMessageLTR = ""
    @State private var showOverlayLTR = false

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if cameraLTR.stateLTR == .readyLTR {
                CameraPreviewLTRView(sessionLTR: cameraLTR.sessionLTR)
                    .ignoresSafeArea()
            }
            LinearGradient(
                colors: [.black.opacity(0.62), .clear, .clear, .black.opacity(0.72)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(spacing: 0) {
                topBarLTR
                Spacer()
                bottomBarLTR
            }
            if cameraLTR.stateLTR == .accessDeniedLTR {
                cameraDeniedOverlayLTR
            } else if cameraLTR.stateLTR == .noDeviceFoundLTR {
                cameraUnavailableOverlayLTR
            }
            if showOverlayLTR {
                foregroundOverlayLTR
            }
            if shutterPulseLTR {
                Color.white.opacity(0.7).ignoresSafeArea().transition(.opacity)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showTargetPickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择目标语言",
                optionsLTR: LanguageLTRCatalog.baiduTargetsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrCameraTargetLanguage")
            }
        }
        .fullScreenCover(item: $cropImageLTR) { imageLTR in
            CropLTRScreen(
                imageLTR: imageLTR.imageLTR,
                targetCodeLTR: targetCodeLTR,
                fromLibraryLTR: imageLTR.fromLibraryLTR
            )
            .environmentObject(appLTR)
            .environmentObject(navigationLTR)
            .environmentObject(membershipLTR)
            .environmentObject(themeLTR)
        }
        .onChange(of: pickerItemLTR) { newItemLTR in
            guard let newItemLTR else { return }
            Task {
                if let dataLTR = try? await newItemLTR.loadTransferable(type: Data.self),
                   let imageLTR = UIImage(data: dataLTR) {
                    await MainActor.run {
                        cropImageLTR = CameraImageLTR(imageLTR: imageLTR, fromLibraryLTR: true)
                        pickerItemLTR = nil
                    }
                } else {
                    await MainActor.run {
                        overlayMessageLTR = "无法读取所选图片"
                        showOverlayLTR = true
                        pickerItemLTR = nil
                    }
                }
            }
        }
        .onChange(of: scenePhaseLTR) { newPhaseLTR in
            if newPhaseLTR == .active {
                if cameraLTR.stateLTR == .readyLTR { Task { await cameraLTR.startLTR() } }
            } else if newPhaseLTR == .background {
                cameraLTR.stopLTR()
            }
        }
        .task {
            await cameraLTR.startLTR()
        }
        .onDisappear {
            cameraLTR.stopLTR()
        }
    }

    private var topBarLTR: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    navigationLTR.popLTR()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("返回")
                Spacer()
                Button {
                    cameraLTR.toggleFlashLTR()
                } label: {
                    Image(systemName: flashSymbolLTR(cameraLTR.flashModeLTR))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("闪光灯")
                Button {
                    cameraLTR.flipLTR()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath.camera")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("切换摄像头")
            }
            .padding(.horizontal, 18)
            Button {
                showTargetPickerLTR = true
            } label: {
                HStack(spacing: 7) {
                    Text("自动检测")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 9, weight: .bold))
                    Text("\(targetLanguageLTR.langLTRFlag) \(targetLanguageLTR.langLTRName)")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 6)
    }

    private var bottomBarLTR: some View {
        HStack {
            PhotosPicker(selection: $pickerItemLTR, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("从相册选择")

            Spacer()
            Button {
                captureLTR()
            } label: {
                ZStack {
                    Circle().stroke(.white.opacity(0.35), lineWidth: 4).frame(width: 82, height: 82)
                    Circle().fill(.white).frame(width: 68, height: 68)
                    if isCapturingLTR {
                        ProgressView().tint(.black)
                    }
                }
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(isCapturingLTR || cameraLTR.stateLTR != .readyLTR)
            .accessibilityLabel("拍照翻译")
            Spacer()

            Button {
                navigationLTR.pushLTR(.arLTR)
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 19, weight: .semibold))
                    Text("AR")
                        .font(.system(size: 9, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(.ultraThinMaterial, in: Circle())
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("实时画面翻译")
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private var cameraDeniedOverlayLTR: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text("无法访问相机")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.white)
            Text("请在系统设置中允许“实时翻译”访问相机，即可拍照翻译。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                if let urlLTR = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(urlLTR)
                }
            } label: {
                Text("前往设置")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.72))
    }

    private var cameraUnavailableOverlayLTR: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.badge.ellipsis")
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text("相机不可用")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.white)
            Text("未检测到可用的摄像头，请稍后重试或从相册选择图片。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("重试") {
                Task { await cameraLTR.startLTR() }
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.black)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.white, in: Capsule())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.72))
    }

    private var foregroundOverlayLTR: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.fill")
                .font(.system(size: 44, weight: .medium))
                .foregroundStyle(.secondary)
            Text(overlayMessageLTR.isEmpty ? "请回到应用继续使用相机" : overlayMessageLTR)
                .font(.system(size: 18, weight: .bold))
                .multilineTextAlignment(.center)
            Text("回到实时翻译后即可继续拍照翻译。")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
        .onTapGesture { showOverlayLTR = false }
    }

    private func captureLTR() {
        guard !isCapturingLTR, cameraLTR.stateLTR == .readyLTR else { return }
        isCapturingLTR = true
        withAnimation(.easeOut(duration: 0.12)) { shutterPulseLTR = true }
        Task {
            let imageLTR = await cameraLTR.capturePhotoLTR()
            await MainActor.run {
                isCapturingLTR = false
                withAnimation(.easeOut(duration: 0.2)) { shutterPulseLTR = false }
                if let imageLTR {
                    cropImageLTR = CameraImageLTR(imageLTR: imageLTR, fromLibraryLTR: false)
                } else {
                    overlayMessageLTR = "拍照失败，请重试"
                    showOverlayLTR = true
                }
            }
        }
    }

    private func flashSymbolLTR(_ modeLTR: AVCaptureDevice.FlashMode) -> String {
        switch modeLTR {
        case .on: return "bolt.fill"
        case .auto: return "bolt.badge.automatic.fill"
        default: return "bolt.slash.fill"
        }
    }
}

struct CropLTRScreen: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    let imageLTR: UIImage
    let targetCodeLTR: String
    let fromLibraryLTR: Bool

    @State private var normalizedImageLTR: UIImage?
    @State private var cornersLTR: [CGPoint] = [
        CGPoint(x: 0.08, y: 0.10),
        CGPoint(x: 0.92, y: 0.08),
        CGPoint(x: 0.90, y: 0.92),
        CGPoint(x: 0.10, y: 0.90)
    ]
    @State private var isTranslatingLTR = false
    @State private var errorMessageLTR: String?
    @State private var resultLTR: CameraTranslationLTRSheetPayload?

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    dismissLTR()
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
                    Text("裁剪需要翻译的区域")
                        .font(.system(size: 19, weight: .bold))
                    Text("拖动四个角，框住文字区域")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("→ \(targetLanguageLTR.langLTRName)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(themeLTR.colorLTR(.ltrActionBlue20, schemeLTRValue: colorSchemeLTR), in: Capsule())
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 10)

            GeometryReader { geoLTR in
                if let normalizedImageLTR {
                    let imageRectLTR = aspectFitRectLTR(
                        imageSizeLTR: normalizedImageLTR.size,
                        containerSizeLTR: geoLTR.size
                    )
                    ZStack(alignment: .topLeading) {
                        Image(uiImage: normalizedImageLTR)
                            .resizable()
                            .interpolation(.high)
                            .frame(width: imageRectLTR.width, height: imageRectLTR.height)
                            .position(x: imageRectLTR.midX, y: imageRectLTR.midY)
                        cropOverlayLTR(imageRectLTR)
                    }
                } else {
                    ProgressView()
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)

            if let errorMessageLTR {
                LTRInlineError(messageLTR: errorMessageLTR)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 8)
            }

            HStack(spacing: 12) {
                Button {
                    dismissLTR()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.backward")
                        Text("返回")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .frame(height: 52)
                    .frame(maxWidth: .infinity)
                    .ltrGlassCard(cornerLTR: 22)
                    .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
                LTRPrimaryButton(
                    titleLTR: "翻译",
                    symbolLTR: "arrow.right",
                    isLoadingLTR: isTranslatingLTR,
                    isEnabledLTR: !isTranslatingLTR,
                    actionLTR: translateCroppedLTR
                )
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 10)
        }
        .background(LTRBackgroundView())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            normalizedImageLTR = ImageCropLTR.normalizedLTR(imageLTR)
        }
        .sheet(item: $resultLTR) { payloadLTR in
            CameraResultLTRSheet(
                resultLTR: payloadLTR.resultLTR,
                targetCodeLTR: targetCodeLTR
            )
            .environmentObject(themeLTR)
        }
    }

    private func cropOverlayLTR(_ imageRectLTR: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            Path { pathLTR in
                let pointsLTR = cornersLTR.map { pointLTR in
                    CGPoint(
                        x: imageRectLTR.minX + pointLTR.x * imageRectLTR.width,
                        y: imageRectLTR.minY + pointLTR.y * imageRectLTR.height
                    )
                }
                guard let firstLTR = pointsLTR.first else { return }
                pathLTR.move(to: firstLTR)
                for pointLTR in pointsLTR.dropFirst() {
                    pathLTR.addLine(to: pointLTR)
                }
                pathLTR.closeSubpath()
            }
            .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR).opacity(0.16))

            Path { pathLTR in
                let pointsLTR = cornersLTR.map { pointLTR in
                    CGPoint(
                        x: imageRectLTR.minX + pointLTR.x * imageRectLTR.width,
                        y: imageRectLTR.minY + pointLTR.y * imageRectLTR.height
                    )
                }
                guard let firstLTR = pointsLTR.first else { return }
                pathLTR.move(to: firstLTR)
                for pointLTR in pointsLTR.dropFirst() {
                    pathLTR.addLine(to: pointLTR)
                }
                pathLTR.closeSubpath()
            }
            .stroke(.white, style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))

            ForEach(0..<cornersLTR.count, id: \.self) { indexLTR in
                let pointLTR = CGPoint(
                    x: imageRectLTR.minX + cornersLTR[indexLTR].x * imageRectLTR.width,
                    y: imageRectLTR.minY + cornersLTR[indexLTR].y * imageRectLTR.height
                )
                Circle()
                    .fill(themeLTR.colorLTR(.ltrAction, schemeLTRValue: colorSchemeLTR))
                    .frame(width: 24, height: 24)
                    .overlay(Circle().stroke(.white, lineWidth: 3))
                    .position(pointLTR)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { valueLTR in
                                let xLTR = (valueLTR.location.x - imageRectLTR.minX) / max(imageRectLTR.width, 1)
                                let yLTR = (valueLTR.location.y - imageRectLTR.minY) / max(imageRectLTR.height, 1)
                                cornersLTR[indexLTR] = CGPoint(
                                    x: min(1, max(0, xLTR)),
                                    y: min(1, max(0, yLTR))
                                )
                            }
                    )
            }
        }
        .frame(width: imageRectLTR.width, height: imageRectLTR.height)
        .position(x: imageRectLTR.midX, y: imageRectLTR.midY)
    }

    private func translateCroppedLTR() {
        guard let normalizedImageLTR, !isTranslatingLTR else { return }
        errorMessageLTR = nil
        isTranslatingLTR = true
        Task {
            do {
                let croppedLTR = ImageCropLTR.cropLTR(imageLTR: normalizedImageLTR, cornersLTR: cornersLTR)
                guard let jpegLTR = ImageCropLTR.jpegDataLTR(croppedLTR) else {
                    throw AppLTRError.invalidLTRInput
                }
                let resultLTRValue = try await appLTR.cameraFeatureLTR.translateLTRImage(jpegLTR, targetLTRCode: targetCodeLTR)
                await MainActor.run {
                    isTranslatingLTR = false
                    resultLTR = CameraTranslationLTRSheetPayload(
                        resultLTR: resultLTRValue,
                        sourceImageLTR: croppedLTR,
                        fromLibraryLTR: fromLibraryLTR
                    )
                }
                await saveCameraRecordLTR(resultLTRValue)
            } catch {
                await MainActor.run {
                    isTranslatingLTR = false
                    errorMessageLTR = (error as? LocalizedError)?.errorDescription ?? "图片翻译失败，请重试"
                }
            }
        }
    }

    @MainActor
    private func saveCameraRecordLTR(_ resultLTRValue: CameraTranslationLTRResult) async {
        let detectedLTR = resultLTRValue.cameraLTRDetectedSourceCode.isEmpty ? "auto" : resultLTRValue.cameraLTRDetectedSourceCode
        let recordLTRValue = TranslationsLTRRecord(
            id: UUID(),
            recordLTRSourceText: resultLTRValue.cameraLTRSourceText,
            recordLTRTargetText: resultLTRValue.cameraLTRTranslatedText,
            recordLTRTransliteration: "",
            recordLTRMeaning: "",
            recordLTRSourceLanguageCode: detectedLTR,
            recordLTRTargetLanguageCode: targetCodeLTR,
            recordLTRSourceName: LanguageLTRCatalog.nameLTR(detectedLTR),
            recordLTRTargetName: LanguageLTRCatalog.nameLTR(targetCodeLTR),
            recordLTRTextSource: "camera",
            recordLTRVoiceSource: "",
            recordLTRCategory: "",
            recordLTRIsFavorite: false,
            recordLTRDateCreate: Date(),
            recordLTRDateUpdate: Date()
        )
        _ = try? await appLTR.saveLTRRecord(recordLTRValue)
    }

    private func aspectFitRectLTR(imageSizeLTR: CGSize, containerSizeLTR: CGSize) -> CGRect {
        guard imageSizeLTR.width > 0, imageSizeLTR.height > 0,
              containerSizeLTR.width > 0, containerSizeLTR.height > 0 else {
            return .zero
        }
        let imageAspectLTR = imageSizeLTR.width / imageSizeLTR.height
        let containerAspectLTR = containerSizeLTR.width / containerSizeLTR.height
        let sizeLTR: CGSize
        if imageAspectLTR > containerAspectLTR {
            sizeLTR = CGSize(width: containerSizeLTR.width, height: containerSizeLTR.width / imageAspectLTR)
        } else {
            sizeLTR = CGSize(width: containerSizeLTR.height * imageAspectLTR, height: containerSizeLTR.height)
        }
        return CGRect(
            x: (containerSizeLTR.width - sizeLTR.width) / 2,
            y: (containerSizeLTR.height - sizeLTR.height) / 2,
            width: sizeLTR.width,
            height: sizeLTR.height
        )
    }
}

struct CameraTranslationLTRSheetPayload: Identifiable {
    let id = UUID()
    let resultLTR: CameraTranslationLTRResult
    let sourceImageLTR: UIImage
    let fromLibraryLTR: Bool
}

struct CameraResultLTRSheet: View {
    @Environment(\.dismiss) private var dismissLTR
    @EnvironmentObject private var themeLTR: ThemeLTRStore

    let resultLTR: CameraTranslationLTRResult
    let targetCodeLTR: String

    @ObservedObject private var speechLTR = SpeechSynthesizerLTR.sharedLTR

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(LanguageLTRCatalog.nameLTR(resultLTR.cameraLTRDetectedSourceCode)) → \(LanguageLTRCatalog.nameLTR(targetCodeLTR))")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                        Text("图片翻译结果")
                            .font(.system(size: 10))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    Spacer()
                    Button {
                        if speechLTR.isSpeakingLTR {
                            speechLTR.stopLTR()
                        } else {
                            speechLTR.speakLTR(textLTRValue: resultLTR.cameraLTRTranslatedText, languageCodeLTR: targetCodeLTR)
                        }
                    } label: {
                        Image(systemName: speechLTR.isSpeakingLTR ? "stop.fill" : "play.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.18), in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    Button {
                        dismissLTR()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.18), in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("关闭")
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if !resultLTR.cameraLTRSourceText.isEmpty {
                            Text(resultLTR.cameraLTRSourceText)
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.55))
                                .textSelection(.enabled)
                        }
                        Text(resultLTR.cameraLTRTranslatedText)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(.white)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(15)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .scrollIndicators(.hidden)
                Text("轻点空白处即可关闭")
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.45))
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 16)
        }
        .preferredColorScheme(.dark)
        .ltrCameraResultPresentation()
        .onTapGesture { dismissLTR() }
    }
}

enum ImageCropLTR {
    static func normalizedLTR(_ imageLTR: UIImage) -> UIImage {
        guard let cgImageLTR = imageLTR.cgImage else { return imageLTR }
        let pixelSizeLTR = CGSize(width: cgImageLTR.width, height: cgImageLTR.height)
        let formatLTR = UIGraphicsImageRendererFormat()
        formatLTR.scale = 1
        formatLTR.opaque = true
        return UIGraphicsImageRenderer(size: pixelSizeLTR, format: formatLTR).image { _ in
            imageLTR.draw(in: CGRect(origin: .zero, size: pixelSizeLTR))
        }
    }

    static func cropLTR(imageLTR: UIImage, cornersLTR: [CGPoint]) -> UIImage {
        guard cornersLTR.count == 4, let ciInputLTR = CIImage(image: imageLTR) else {
            return imageLTR
        }
        let extentLTR = ciInputLTR.extent
        guard extentLTR.width > 0, extentLTR.height > 0 else { return imageLTR }
        let pixelLTR = cornersLTR.map { pointLTR in
            CIVector(
                x: extentLTR.minX + pointLTR.x * extentLTR.width,
                y: extentLTR.minY + (1 - pointLTR.y) * extentLTR.height
            )
        }
        guard let filterLTR = CIFilter(name: "CIPerspectiveCorrection") else { return imageLTR }
        filterLTR.setValue(ciInputLTR, forKey: kCIInputImageKey)
        filterLTR.setValue(pixelLTR[0], forKey: "inputTopLeft")
        filterLTR.setValue(pixelLTR[1], forKey: "inputTopRight")
        filterLTR.setValue(pixelLTR[3], forKey: "inputBottomLeft")
        filterLTR.setValue(pixelLTR[2], forKey: "inputBottomRight")
        guard let outputCILTR = filterLTR.outputImage else { return imageLTR }
        let contextLTR = CIContext(options: [.cacheIntermediates: false])
        guard let cgOutLTR = contextLTR.createCGImage(outputCILTR, from: outputCILTR.extent) else {
            return imageLTR
        }
        let croppedLTR = UIImage(cgImage: cgOutLTR, scale: 1, orientation: .up)
        let maxEdgeLTR = 500 * UIScreen.main.scale
        let longEdgeLTR = max(croppedLTR.size.width, croppedLTR.size.height)
        guard longEdgeLTR > maxEdgeLTR, longEdgeLTR > 0 else { return croppedLTR }
        let ratioLTR = maxEdgeLTR / longEdgeLTR
        let targetSizeLTR = CGSize(width: croppedLTR.size.width * ratioLTR, height: croppedLTR.size.height * ratioLTR)
        let formatLTR = UIGraphicsImageRendererFormat()
        formatLTR.scale = 1
        formatLTR.opaque = true
        return UIGraphicsImageRenderer(size: targetSizeLTR, format: formatLTR).image { _ in
            croppedLTR.draw(in: CGRect(origin: .zero, size: targetSizeLTR))
        }
    }

    static func jpegDataLTR(_ imageLTR: UIImage) -> Data? {
        let normalizedLTR = normalizedLTR(imageLTR)
        let resizedLTR = resizeIfNeededLTR(normalizedLTR, maxLongEdgeLTR: 2048)
        for qualityLTR in [0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3] {
            if let dataLTR = resizedLTR.jpegData(compressionQuality: qualityLTR), dataLTR.count <= 3_800_000 {
                return dataLTR
            }
        }
        return resizedLTR.jpegData(compressionQuality: 0.25)
    }

    private static func resizeIfNeededLTR(_ imageLTR: UIImage, maxLongEdgeLTR: CGFloat) -> UIImage {
        let longEdgeLTR = max(imageLTR.size.width, imageLTR.size.height)
        guard longEdgeLTR > maxLongEdgeLTR, longEdgeLTR > 0 else { return imageLTR }
        let ratioLTR = maxLongEdgeLTR / longEdgeLTR
        let targetLTR = CGSize(width: imageLTR.size.width * ratioLTR, height: imageLTR.size.height * ratioLTR)
        let formatLTR = UIGraphicsImageRendererFormat()
        formatLTR.scale = 1
        formatLTR.opaque = true
        return UIGraphicsImageRenderer(size: targetLTR, format: formatLTR).image { _ in
            imageLTR.draw(in: CGRect(origin: .zero, size: targetLTR))
        }
    }
}


private extension View {
    @ViewBuilder
    func ltrCameraResultPresentation() -> some View {
        if #available(iOS 16.4, *) {
            self
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(34)
                .presentationBackground(.ultraThinMaterial)
        } else {
            self
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}
