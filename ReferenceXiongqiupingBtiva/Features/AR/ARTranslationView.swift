import SwiftUI
import ARKit
import SceneKit
import UIKit

struct ARCardData: Identifiable {
    let id = UUID()
    let sourceText: String
    let translatedText: String
    let sourceLanguage: AppLanguage
    let targetLanguage: AppLanguage
    let transliteration: String?
}

@MainActor
final class ARViewModel: ObservableObject {
    @Published var mode: Int = 1 // 0 = 物体, 1 = 文本
    @Published var card: ARCardData?
    @Published var message: String?
    @Published var isScanning = false
    @Published var hasStarted = false
    @Published var noCamera = false

    weak var sceneView: ARSCNView?
    private var lastScan = Date.distantPast
    private let settings = SettingsStore.shared
    private let network = NetworkMonitor.shared

    var modeName: String { mode == 0 ? "物体" : "文本" }

    func start() {
        hasStarted = true
        message = "将镜头对准画面中的文字"
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) { [weak self] in
            guard let self, self.message == "将镜头对准画面中的文字" else { return }
            self.message = nil
        }
    }

    func handleFrame() {
        guard mode == 1, card == nil, !isScanning, Date().timeIntervalSince(lastScan) > 2.6 else { return }
        lastScan = Date()
        scan()
    }

    func scan() {
        guard let sceneView, !isScanning else { return }
        if !network.isConnected {
            message = "网络连接不可用"
            return
        }
        isScanning = true
        let snapshot = sceneView.snapshot()
        Task {
            defer { isScanning = false }
            do {
                let recognized = try await OCRService.shared.recognize(image: snapshot, language: settings.sourceLanguage)
                let translation = try await LocalTranslationService.shared.translate(
                    text: recognized,
                    source: settings.sourceLanguage,
                    target: settings.targetLanguage
                )
                card = ARCardData(
                    sourceText: recognized,
                    translatedText: translation.text,
                    sourceLanguage: translation.detectedSource,
                    targetLanguage: settings.targetLanguage,
                    transliteration: translation.transliteration
                )
                message = nil
            } catch {
                message = (error as? LocalizedError)?.errorDescription ?? "没有识别到内容"
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
                    self?.message = nil
                }
            }
        }
    }

    func clear() {
        card = nil
        message = "将镜头对准画面中的文字"
    }
}

struct ARTranslationView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var settings = SettingsStore.shared
    @EnvironmentObject private var router: AppRouter
    @StateObject private var model = ARViewModel()
    @State private var showLanguagePicker = false

    private var arSupported: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    var body: some View {
        ZStack {
            if arSupported {
                ARSceneContainer(model: model)
                    .ignoresSafeArea()
                gradientOverlay
            } else {
                unsupportedBackground
            }

            VStack(spacing: 0) {
                topBar
                Spacer()
                if let message = model.message {
                    messageBubble(message)
                }
                if let card = model.card {
                    cardView(card)
                        .padding(.bottom, 20)
                }
                bottomBar
            }

            if !arSupported {
                unsupportedOverlay
            }

            if model.isScanning {
                ProgressView()
                    .tint(.white)
                    .padding(14)
                    .background(Circle().fill(.ultraThinMaterial))
            }
        }
        .onAppear {
            model.start()
        }
    }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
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
                    router.presentLanguagePicker(.target)
                } label: {
                    HStack(spacing: 5) {
                        Text(settings.targetLanguage.flag)
                        Text(settings.targetLanguage.name)
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .frame(height: 38)
                    .background(Capsule().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 16)

            PillSegmentedControl(items: ["物体", "文本"], selected: $model.mode)
                .frame(width: 230)
                .onChange(of: model.mode) { mode in
                    model.card = nil
                    model.message = mode == 0 ? "对准一个物体并轻点它" : "将镜头对准画面中的文字"
                }
        }
        .padding(.top, 6)
    }

    private var bottomBar: some View {
        HStack {
            VStack(spacing: 3) {
                Button {
                    model.clear()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(Circle().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
                Text("清除")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            Button {
                model.scan()
            } label: {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.9), lineWidth: 3).frame(width: 78, height: 78)
                    Circle().fill(Color.white.opacity(0.18)).frame(width: 62, height: 62)
                    Image(systemName: "viewfinder")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(!arSupported)
            Spacer()
            VStack(spacing: 3) {
                Button {
                    router.open(.camera)
                } label: {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(Circle().fill(.ultraThinMaterial))
                }
                .buttonStyle(.plain)
                Text("相机")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 36)
        .padding(.bottom, 24)
        .padding(.top, 8)
    }

    private func messageBubble(_ message: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 12, weight: .semibold))
            Text(message)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(2)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 14)
        .frame(minHeight: 38)
        .background(Capsule().fill(.ultraThinMaterial))
        .padding(.bottom, 14)
    }

    private func cardView(_ card: ARCardData) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(card.sourceLanguage.flag)
                Text(card.sourceLanguage.name)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Button {
                    model.clear()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(card.sourceText)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(4)
                    Text(card.translatedText)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                    if let transliteration = card.transliteration, !transliteration.isEmpty {
                        Text(transliteration)
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 190)

            HStack(spacing: 8) {
                Button {
                    UIPasteboard.general.string = card.translatedText
                    ToastCenter.shared.show("译文已复制")
                } label: {
                    Label("复制", systemImage: "doc.on.doc")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(.plain)
                Button {
                    SpeechSynthService.shared.speak(card.translatedText, language: card.targetLanguage)
                } label: {
                    Label("朗读", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(.plain)
                Spacer()
                Text(card.targetLanguage.name)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 0.7)
        )
        .padding(.horizontal, 20)
    }

    private var unsupportedBackground: some View {
        LinearGradient(
            colors: [Color(hex: 0x0B1020), Color(hex: 0x18243A)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var unsupportedOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "arkit")
                .font(.system(size: 48, weight: .medium))
                .foregroundColor(.white.opacity(0.85))
            Text("此设备暂不支持 AR")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            Text("AR 实时翻译需要支持 ARKit 的摄像头设备。\n你仍可以使用拍照翻译或从相册导入。")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            HStack(spacing: 10) {
                Button("拍照翻译") {
                    router.open(.camera)
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 20)
                .frame(height: 44)
                .background(Capsule().fill(Color.white))
                Button("返回首页") {
                    router.open(.home)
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

    private var gradientOverlay: some View {
        VStack {
            LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 180)
            Spacer()
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                .frame(height: 240)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - ARKit 容器

struct ARSceneContainer: UIViewRepresentable {
    let model: ARViewModel

    func makeUIView(context: Context) -> ARSCNView {
        let sceneView = ARSCNView(frame: .zero)
        sceneView.delegate = context.coordinator
        sceneView.automaticallyUpdatesLighting = true
        sceneView.scene = SCNScene()
        model.sceneView = sceneView

        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal]
        sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        return sceneView
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        model.sceneView = uiView
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    final class Coordinator: NSObject, ARSCNViewDelegate, ARSessionDelegate {
        let model: ARViewModel
        private var frameCounter = 0

        init(model: ARViewModel) {
            self.model = model
        }

        func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
            frameCounter += 1
            guard frameCounter % 90 == 0 else { return }
            Task { @MainActor in
                model.handleFrame()
            }
        }
    }

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: Coordinator) {
        uiView.session.pause()
    }
}
