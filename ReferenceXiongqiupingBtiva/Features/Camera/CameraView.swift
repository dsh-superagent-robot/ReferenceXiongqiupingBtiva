import SwiftUI
import PhotosUI
import UIKit

struct CameraView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @ObservedObject private var network = NetworkMonitor.shared
    @EnvironmentObject private var router: AppRouter
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var camera = CameraController()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var cropItem: CropPresentation?
    @State private var saveCropToHistory = true
    @State private var processing = false
    @State private var processingMessage = "正在识别文字…"
    @State private var result: OCRTranslationResult?
    @State private var showFlash = false
    @State private var showPermissionHint = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if camera.status == .ready {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
                gradientOverlay
            } else {
                unavailableBackground
            }

            if camera.status == .accessDenied {
                permissionDeniedOverlay
            } else if camera.status == .noDeviceFound {
                noDeviceOverlay
            } else if camera.status == .notDetermined {
                ProgressView("正在启动相机…")
                    .tint(.white)
                    .foregroundColor(.white)
            }

            VStack(spacing: 0) {
                topBar
                Spacer()
                if camera.status == .ready {
                    hintBar
                }
                bottomBar
            }

            if showFlash {
                Color.white.opacity(0.8).ignoresSafeArea()
            }

            if processing {
                processingOverlay
            }

            if scenePhase != .active, camera.status == .ready {
                fullScreenRequiredOverlay
            }
        }
        .onAppear {
            camera.prepare()
        }
        .onDisappear {
            camera.stop()
        }
        .onChange(of: selectedPhoto) { item in
            guard let item else { return }
            loadPhoto(item)
        }
        .fullScreenCover(item: $cropItem) { item in
            CropView(
                image: item.image,
                sourceLanguage: settings.sourceLanguage,
                targetLanguage: settings.targetLanguage
            ) { cropped in
                cropItem = nil
                guard let cropped else { return }
                process(image: cropped, saveToHistory: item.saveToHistory)
            }
            .environmentObject(router)
        }
        .sheet(item: $result) { result in
            OCRResultView(result: result)
                .environmentObject(router)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(34)
                .preferredColorScheme(.dark)
        }
        .alert("需要相机权限", isPresented: $showPermissionHint) {
            Button("前往设置") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("请在系统设置中允许实时翻译访问相机，或使用相册中的图片。")
        }
    }

    // MARK: - 顶部

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                camera.stop()
                router.open(.home)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(.ultraThinMaterial))
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                router.presentLanguagePicker(.source)
            } label: {
                HStack(spacing: 5) {
                    Text(settings.sourceLanguage.flag)
                    Text(settings.sourceLanguage.name)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .frame(height: 38)
                .background(Capsule().fill(.ultraThinMaterial))
            }
            .buttonStyle(.plain)

            if camera.status == .ready {
                Button {
                    camera.cycleFlash()
                } label: {
                    Image(systemName: camera.flashIcon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
                Button {
                    camera.switchCamera()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath.camera")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }

    // MARK: - 提示

    private var hintBar: some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: "viewfinder")
                Text("将文字放入取景框，拍照后裁剪识别")
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white.opacity(0.9))
            .padding(.horizontal, 14)
            .frame(height: 34)
            .background(Capsule().fill(.ultraThinMaterial))
            if !network.isConnected {
                Text("当前离线，仍可使用已下载的语言包")
                    .font(.system(size: 10))
                    .foregroundColor(.orange)
            }
        }
        .padding(.bottom, 18)
    }

    // MARK: - 底部

    private var bottomBar: some View {
        HStack(alignment: .center) {
            VStack(spacing: 4) {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    bottomCircle(icon: "photo.on.rectangle", label: "相册")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("cameraLibraryButton")
                Button {
                    openSample()
                } label: {
                    Text("示例")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("cameraSampleButton")
            }
            .frame(width: 80)

            Spacer()

            Button {
                capturePhoto()
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.9), lineWidth: 4)
                        .frame(width: 86, height: 86)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 70, height: 70)
                    if camera.isCapturing {
                        ProgressView().tint(.black)
                    }
                }
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(camera.status != .ready || camera.isCapturing)
            .accessibilityIdentifier("cameraShutterButton")

            Spacer()

            VStack(spacing: 4) {
                Button {
                    router.open(.ar)
                } label: {
                    bottomCircle(icon: "arkit", label: "AR")
                }
                .buttonStyle(.plain)
                Text("AR 实时")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(width: 80)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .padding(.top, 10)
    }

    private func bottomCircle(icon: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 54, height: 54)
                .background(Circle().fill(.ultraThinMaterial))
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
        }
    }

    // MARK: - 权限/设备

    private var unavailableBackground: some View {
        LinearGradient(
            colors: [Color(hex: 0x10131A), Color(hex: 0x1B2433)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var permissionDeniedOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 44, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
            Text("相机访问被拒绝")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            Text("请在系统设置中允许实时翻译访问相机，\n或直接从相册导入图片。")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            HStack(spacing: 10) {
                Button("前往设置") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 20)
                .frame(height: 44)
                .background(Capsule().fill(Color.white))
                Button("使用相册") {
                    openSample()
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .frame(height: 44)
                .background(Capsule().fill(Color.white.opacity(0.16)))
            }
            .buttonStyle(.plain)
        }
        .padding(30)
    }

    private var noDeviceOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.metering.unknown")
                .font(.system(size: 44, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
            Text("相机不可用")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            Text("当前设备没有可用的摄像头。\n可以导入相册图片，或使用示例图片体验拍照翻译。")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            VStack(spacing: 10) {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Text("从相册选择图片")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 220, height: 46)
                        .background(Capsule().fill(Color.white))
                }
                .buttonStyle(.plain)
                Button {
                    openSample()
                } label: {
                    Text("使用示例图片")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 46)
                        .background(Capsule().fill(Color.white.opacity(0.16)))
                }
                .buttonStyle(.plain)
                Button {
                    router.open(.home)
                } label: {
                    Text("返回首页")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .padding(30)
    }

    private var fullScreenRequiredOverlay: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "rectangle.expand.vertical")
                    .font(.system(size: 42, weight: .medium))
                    .foregroundColor(.white)
                Text("需要全屏使用相机")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("请将应用恢复到全屏，再继续使用相机取景。")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
            }
            .padding(48)
        }
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 12) {
                ProgressView().tint(.white)
                Text(processingMessage)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
        }
    }

    private var gradientOverlay: some View {
        VStack {
            LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 180)
            Spacer()
            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                .frame(height: 220)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - 动作

    private func capturePhoto() {
        guard camera.status == .ready else {
            showPermissionHint = true
            return
        }
        camera.capturePhoto { image in
            guard let image else {
                ToastCenter.shared.show("拍照失败，请重试", icon: "camera", color: .orange)
                return
            }
            withAnimation(.easeOut(duration: 0.1)) { showFlash = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.easeIn(duration: 0.2)) { showFlash = false }
            }
            saveCropToHistory = false
            presentCrop(image)
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem) {
        processing = true
        processingMessage = "正在读取图片…"
        Task {
            defer { processing = false }
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                ToastCenter.shared.show("图片读取失败，请重新选择", icon: "photo", color: .orange)
                return
            }
            saveCropToHistory = true
            presentCrop(image)
        }
    }

    private func openSample() {
        let image = SampleImageFactory.makeSample()
        saveCropToHistory = true
        presentCrop(image)
    }

    private func presentCrop(_ image: UIImage) {
        cropItem = CropPresentation(image: image, saveToHistory: saveCropToHistory)
    }

    private func process(image: UIImage, saveToHistory: Bool) {
        processing = true
        processingMessage = "正在识别文字…"
        Task {
            defer { processing = false }
            do {
                let recognized = try await OCRService.shared.recognize(image: image, language: settings.sourceLanguage)
                processingMessage = "正在翻译…"
                let lines = recognized
                    .split(separator: "\n")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                var outputs: [TranslationOutput] = []
                var lastError: String?
                for line in lines {
                    do {
                        let translated = try await LocalTranslationService.shared.translate(
                            text: line,
                            source: settings.sourceLanguage,
                            target: settings.targetLanguage
                        )
                        outputs.append(translated)
                    } catch {
                        lastError = (error as? LocalizedError)?.errorDescription
                    }
                }
                let translatedText = outputs.map(\.text).joined(separator: "\n")
                let transliteration = outputs.compactMap(\.transliteration).joined(separator: "\n")
                let detected = outputs.first?.detectedSource ?? settings.sourceLanguage
                let errorText = outputs.isEmpty ? (lastError ?? "翻译失败，请稍后重试。") : nil

                var recordID: String?
                if !translatedText.isEmpty, saveToHistory {
                    let record = TranslationRecord(
                        sourceText: recognized,
                        targetText: translatedText,
                        sourceLanguageCode: detected.code,
                        targetLanguageCode: settings.targetLanguage.code,
                        sourceLanguageName: detected.name,
                        targetLanguageName: settings.targetLanguage.name,
                        transliteration: transliteration.isEmpty ? nil : transliteration,
                        source: .camera,
                        provider: "相机 · 本地引擎"
                    )
                    recordID = TranslationStore.shared.add(record).id
                }

                result = OCRTranslationResult(
                    sourceText: recognized,
                    translatedText: translatedText,
                    transliteration: transliteration.isEmpty ? nil : transliteration,
                    detectedLanguage: detected,
                    targetLanguage: settings.targetLanguage,
                    recordID: recordID,
                    errorText: errorText,
                    image: image
                )
            } catch {
                let message = (error as? LocalizedError)?.errorDescription ?? "文字识别失败，请重试。"
                ToastCenter.shared.show(message, icon: "text.viewfinder", color: .orange)
            }
        }
    }
}

// MARK: - 结果模型

struct CropPresentation: Identifiable {
    let id = UUID()
    let image: UIImage
    let saveToHistory: Bool
}

struct OCRTranslationResult: Identifiable {
    let id = UUID()
    let sourceText: String
    let translatedText: String
    let transliteration: String?
    let detectedLanguage: AppLanguage
    let targetLanguage: AppLanguage
    let recordID: String?
    let errorText: String?
    let image: UIImage
}

// MARK: - 示例图片

enum SampleImageFactory {
    static func makeSample() -> UIImage {
        let size = CGSize(width: 900, height: 1200)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let colors = [UIColor(hex: 0x0F2027).cgColor, UIColor(hex: 0x203A43).cgColor, UIColor(hex: 0x2C5364).cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.5, 1])!
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])

            // 模拟街头标牌
            let panel = CGRect(x: 70, y: 300, width: size.width - 140, height: 520)
            let panelPath = UIBezierPath(roundedRect: panel, cornerRadius: 32)
            UIColor(hex: 0xF6F1E7).setFill()
            panelPath.fill()

            let title = "CITY TRANSIT"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 54, weight: .bold),
                .foregroundColor: UIColor(hex: 0x1D3557)
            ]
            title.draw(at: CGPoint(x: 120, y: 350), withAttributes: titleAttributes)

            let subtitle = "Where is the nearest subway station?"
            let subtitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 42, weight: .medium),
                .foregroundColor: UIColor(hex: 0x2B2D42)
            ]
            subtitle.draw(in: CGRect(x: 120, y: 450, width: panel.width - 100, height: 160), withAttributes: subtitleAttributes)

            let third = "Thank you for your help."
            let thirdAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 38, weight: .regular),
                .foregroundColor: UIColor(hex: 0x457B9D)
            ]
            third.draw(in: CGRect(x: 120, y: 620, width: panel.width - 100, height: 100), withAttributes: thirdAttributes)

            let arrow = "→  Line 2 · Central Station"
            let arrowAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .semibold),
                .foregroundColor: UIColor(hex: 0xE63946)
            ]
            arrow.draw(at: CGPoint(x: 120, y: 720), withAttributes: arrowAttributes)
        }
    }
}
