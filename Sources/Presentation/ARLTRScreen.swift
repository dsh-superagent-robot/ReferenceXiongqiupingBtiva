// Architecture: MicrokernelModules
// Layer: Presentation

import SwiftUI
import ARKit
import SceneKit
import Vision
import UIKit
import simd

struct ARTextBlockLTR: Sendable {
    let textLTR: String
    var translatedLTR: String
    let xLTR: Double
    let yLTR: Double
    let widthLTR: Double
    let heightLTR: Double
}

enum ARModeLTR: String, CaseIterable, Identifiable {
    case textLTR
    case objectLTR

    var id: String { rawValue }
    var titleLTR: String {
        switch self {
        case .textLTR: return "文本"
        case .objectLTR: return "物体"
        }
    }
    var symbolLTR: String {
        switch self {
        case .textLTR: return "text.viewfinder"
        case .objectLTR: return "cube.transparent"
        }
    }
}

actor ARTranslationLTRService {
    private let volcanoLTRClient = VolcanoLTRClient()

    func recognizeLTR(imageDataLTRValue: Data) async -> [ARTextBlockLTR] {
        guard let imageSourceLTR = CGImageSourceCreateWithData(imageDataLTRValue as CFData, nil),
              let cgImageLTR = CGImageSourceCreateImageAtIndex(imageSourceLTR, 0, nil) else {
            return []
        }
        let requestLTR = VNRecognizeTextRequest()
        requestLTR.recognitionLevel = .accurate
        requestLTR.usesLanguageCorrection = true
        let handlerLTR = VNImageRequestHandler(cgImage: cgImageLTR, options: [:])
        do {
            try handlerLTR.perform([requestLTR])
        } catch {
            return []
        }
        let observationsLTR = requestLTR.results ?? []
        return observationsLTR.compactMap { observationLTR in
            guard let textLTR = observationLTR.topCandidates(1).first?.string,
                  !textLTR.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            let boxLTR = observationLTR.boundingBox
            return ARTextBlockLTR(
                textLTR: textLTR,
                translatedLTR: "",
                xLTR: Double(boxLTR.origin.x),
                yLTR: Double(boxLTR.origin.y),
                widthLTR: Double(boxLTR.width),
                heightLTR: Double(boxLTR.height)
            )
        }
    }

    func translateLTR(blocksLTRValue: [ARTextBlockLTR], targetLTRCode: String) async -> [ARTextBlockLTR] {
        guard !blocksLTRValue.isEmpty else { return [] }
        var translatedBlocksLTR = blocksLTRValue
        let chunksLTR = stride(from: 0, to: blocksLTRValue.count, by: 16).map {
            Array(blocksLTRValue[$0..<min($0 + 16, blocksLTRValue.count)])
        }
        for (indexLTR, chunkLTR) in chunksLTR.enumerated() {
            let textsLTR = chunkLTR.map(\.textLTR)
            do {
                let resultLTR = try await volcanoLTRClient.translateLTR(
                    textsLTRValue: textsLTR,
                    sourceLTRCode: "auto",
                    targetLTRCode: targetLTRCode
                )
                let startIndexLTR = indexLTR * 16
                for (offsetLTR, translationLTR) in resultLTR.translations.enumerated() {
                    let indexLTRValue = startIndexLTR + offsetLTR
                    if indexLTRValue < translatedBlocksLTR.count {
                        translatedBlocksLTR[indexLTRValue].translatedLTR = translationLTR
                    }
                }
            } catch {
                return translatedBlocksLTR
            }
        }
        return translatedBlocksLTR.filter { !$0.translatedLTR.isEmpty }
    }

    func classifyLTR(imageDataLTRValue: Data) async -> String? {
        guard let imageSourceLTR = CGImageSourceCreateWithData(imageDataLTRValue as CFData, nil),
              let cgImageLTR = CGImageSourceCreateImageAtIndex(imageSourceLTR, 0, nil) else {
            return nil
        }
        let requestLTR = VNClassifyImageRequest()
        let handlerLTR = VNImageRequestHandler(cgImage: cgImageLTR, options: [:])
        do {
            try handlerLTR.perform([requestLTR])
        } catch {
            return nil
        }
        return requestLTR.results?.first?.identifier
    }

    func translateSingleLTR(_ textLTR: String, targetLTRCode: String) async -> String? {
        do {
            let resultLTR = try await volcanoLTRClient.translateLTR(
                textsLTRValue: [textLTR],
                sourceLTRCode: "auto",
                targetLTRCode: targetLTRCode
            )
            return resultLTR.translations.first
        } catch {
            return nil
        }
    }
}

@MainActor
final class ARSceneCoordinatorLTR: NSObject {
    var targetCodeLTR = "en"
    var modeLTR: ARModeLTR = .textLTR
    var onStatusLTR: ((String) -> Void)?
    var onTapBlockLTR: ((ARTextBlockLTR) -> Void)?

    weak var sceneViewLTR: ARSCNView?
    var cameraFeatureLTR: CameraLTRFeature?
    private let serviceLTR = ARTranslationLTRService()
    private var timerLTR: Timer?
    private var translationNodesLTR: [SCNNode] = []
    private var blocksByNodeLTR: [String: ARTextBlockLTR] = [:]
    private var isProcessingLTR = false
    private var generationLTR = 0
    private var isRunningLTR = false
    private var lastCapturedPositionLTR: SIMD3<Float>?

    func attachLTR(_ sceneViewLTRValue: ARSCNView) {
        sceneViewLTR = sceneViewLTRValue
        let tapLTR = UITapGestureRecognizer(target: self, action: #selector(handleTapLTR(_:)))
        let doubleTapLTR = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTapLTR(_:)))
        doubleTapLTR.numberOfTapsRequired = 2
        tapLTR.require(toFail: doubleTapLTR)
        sceneViewLTRValue.addGestureRecognizer(tapLTR)
        sceneViewLTRValue.addGestureRecognizer(doubleTapLTR)
        startTimerLTR()
    }

    func detachLTR() {
        timerLTR?.invalidate()
        timerLTR = nil
        generationLTR += 1
        removeAllAnchorsLTR()
        sceneViewLTR?.session.pause()
        isRunningLTR = false
    }

    func updateTargetLTR(_ targetLTR: String, modeLTR: ARModeLTR) {
        guard targetCodeLTR != targetLTR || self.modeLTR != modeLTR else { return }
        targetCodeLTR = targetLTR
        self.modeLTR = modeLTR
        restartLTR(status: "已切换目标语言，正在重新识别…")
    }

    func restartLTR(status: String) {
        generationLTR += 1
        lastCapturedPositionLTR = nil
        removeAllAnchorsLTR()
        onStatusLTR?(status)
    }

    private func startTimerLTR() {
        timerLTR?.invalidate()
        timerLTR = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.captureAndProcessLTR() }
        }
        onStatusLTR?("保持稳定，正在识别画面中的内容…")
    }

    private func captureAndProcessLTR() {
        guard !isProcessingLTR,
              let sceneViewLTR,
              let frameLTR = sceneViewLTR.session.currentFrame,
              frameLTR.camera.trackingState == .normal else {
            return
        }
        isProcessingLTR = true
        let generationLTRValue = generationLTR
        let targetLTRValue = targetCodeLTR
        let modeLTRValue = modeLTR
        let viewportLTR = sceneViewLTR.bounds.size
        let cameraTransformLTR = frameLTR.camera.transform
        let forwardLTR = -SIMD3<Float>(cameraTransformLTR.columns.2.x, cameraTransformLTR.columns.2.y, cameraTransformLTR.columns.2.z)
        let originLTR = SIMD3<Float>(cameraTransformLTR.columns.3.x, cameraTransformLTR.columns.3.y, cameraTransformLTR.columns.3.z)
        if let lastCapturedPositionLTR, simd_length(originLTR - lastCapturedPositionLTR) < 0.20 {
            isProcessingLTR = false
            return
        }
        lastCapturedPositionLTR = originLTR
        let fallbackPositionLTR = originLTR + simd_normalize(forwardLTR) * 0.5
        for nodeLTR in translationNodesLTR {
            nodeLTR.isHidden = true
        }
        let snapshotLTR = sceneViewLTR.snapshot()
        for nodeLTR in translationNodesLTR {
            nodeLTR.isHidden = false
        }
        guard let jpegLTR = snapshotLTR.jpegData(compressionQuality: 0.72) else {
            isProcessingLTR = false
            return
        }
        onStatusLTR?("正在识别并翻译…")
        let cameraFeatureLTRValue = cameraFeatureLTR
        Task.detached(priority: .userInitiated) { [serviceLTR, weak self] in
            var translatedBlocksLTR: [ARTextBlockLTR] = []
            var objectLabelLTR: String?
            if modeLTRValue == .textLTR {
                if let cameraFeatureLTRValue,
                   let cameraResultLTR = try? await cameraFeatureLTRValue.translateLTRImage(jpegLTR, targetLTRCode: targetLTRValue) {
                    let pixelSizeLTR = cameraResultLTR.cameraLTRImagePixelSize
                    if pixelSizeLTR.width > 0, pixelSizeLTR.height > 0 {
                        translatedBlocksLTR = cameraResultLTR.cameraLTRBlocks.compactMap { blockLTR in
                            guard blockLTR.blockLTRPoints.count >= 4 else { return nil }
                            let xsLTR = blockLTR.blockLTRPoints.map { Double($0.x) }
                            let ysLTR = blockLTR.blockLTRPoints.map { Double($0.y) }
                            guard let minXTR = xsLTR.min(), let maxXTR = xsLTR.max(),
                                  let minYTR = ysLTR.min(), let maxYTR = ysLTR.max(),
                                  maxXTR > minXTR, maxYTR > minYTR else { return nil }
                            let widthLTR = Double(pixelSizeLTR.width)
                            let heightLTR = Double(pixelSizeLTR.height)
                            return ARTextBlockLTR(
                                textLTR: blockLTR.blockLTRSourceText,
                                translatedLTR: blockLTR.blockLTRTranslatedText,
                                xLTR: minXTR / widthLTR,
                                yLTR: 1 - maxYTR / heightLTR,
                                widthLTR: (maxXTR - minXTR) / widthLTR,
                                heightLTR: (maxYTR - minYTR) / heightLTR
                            )
                        }
                    }
                }
                if translatedBlocksLTR.isEmpty {
                    let blocksLTR = await serviceLTR.recognizeLTR(imageDataLTRValue: jpegLTR)
                    translatedBlocksLTR = await serviceLTR.translateLTR(blocksLTRValue: blocksLTR, targetLTRCode: targetLTRValue)
                }
            } else if let labelLTR = await serviceLTR.classifyLTR(imageDataLTRValue: jpegLTR) {
                let translatedLTR = await serviceLTR.translateSingleLTR(labelLTR.replacingOccurrences(of: "_", with: " "), targetLTRCode: targetLTRValue)
                objectLabelLTR = labelLTR
                if let translatedLTR {
                    translatedBlocksLTR = [
                        ARTextBlockLTR(
                            textLTR: labelLTR.replacingOccurrences(of: "_", with: " "),
                            translatedLTR: translatedLTR,
                            xLTR: 0.3,
                            yLTR: 0.4,
                            widthLTR: 0.4,
                            heightLTR: 0.18
                        )
                    ]
                }
            }
            await MainActor.run {
                guard let self, generationLTRValue == self.generationLTR else {
                    self?.isProcessingLTR = false
                    return
                }
                self.placeBlocksLTR(
                    translatedBlocksLTR,
                    fallbackPositionLTR: fallbackPositionLTR,
                    viewportLTR: viewportLTR,
                    objectLabelLTR: objectLabelLTR
                )
                self.isProcessingLTR = false
            }
        }
    }

    private func placeBlocksLTR(
        _ blocksLTR: [ARTextBlockLTR],
        fallbackPositionLTR: SIMD3<Float>,
        viewportLTR: CGSize,
        objectLabelLTR: String?
    ) {
        guard let sceneViewLTR else { return }
        removeAllAnchorsLTR()
        blocksByNodeLTR.removeAll()
        guard !blocksLTR.isEmpty else {
            onStatusLTR?(objectLabelLTR == nil ? "未找到可翻译的文字，移动或双击重新识别" : "未识别到物体，移动或双击重新识别")
            return
        }
        var addedLTR = 0
        for (indexLTR, blockLTR) in blocksLTR.prefix(14).enumerated() {
            let screenXTR = (blockLTR.xLTR + blockLTR.widthLTR / 2) * Double(viewportLTR.width)
            let screenYTR = (1 - (blockLTR.yLTR + blockLTR.heightLTR / 2)) * Double(viewportLTR.height)
            let screenPointLTR = CGPoint(x: screenXTR, y: screenYTR)
            let worldPositionLTR: SIMD3<Float>
            if let queryLTR = sceneViewLTR.raycastQuery(from: screenPointLTR, allowing: .estimatedPlane, alignment: .any),
               let hitLTR = sceneViewLTR.session.raycast(queryLTR).first {
                let transformLTR = hitLTR.worldTransform
                worldPositionLTR = SIMD3<Float>(transformLTR.columns.3.x, transformLTR.columns.3.y, transformLTR.columns.3.z)
            } else {
                worldPositionLTR = fallbackPositionLTR
            }
            let textureLTR = renderTextureLTR(
                sourceLTR: blockLTR.textLTR,
                translatedLTR: blockLTR.translatedLTR,
                widthLTR: CGFloat(max(0.2, min(1.0, blockLTR.widthLTR * 1.6)))
            )
            let aspectLTR = CGFloat(textureLTR.size.width / max(textureLTR.size.height, 1))
            let planeWidthLTR = CGFloat(max(0.18, min(0.55, blockLTR.widthLTR * 0.75)))
            let planeHeightLTR = max(0.05, planeWidthLTR / max(aspectLTR, 0.6))
            let planeLTR = SCNPlane(width: planeWidthLTR, height: planeHeightLTR)
            let materialLTR = SCNMaterial()
            materialLTR.diffuse.contents = textureLTR
            materialLTR.lightingModel = .constant
            materialLTR.isDoubleSided = true
            materialLTR.transparency = 0.94
            planeLTR.materials = [materialLTR]
            let nodeLTR = SCNNode(geometry: planeLTR)
            nodeLTR.name = "ar-block-\(indexLTR)"
            nodeLTR.position = SCNVector3(worldPositionLTR.x, worldPositionLTR.y, worldPositionLTR.z)
            nodeLTR.constraints = [SCNBillboardConstraint()]
            nodeLTR.scale = SCNVector3(0.001, 0.001, 0.001)
            nodeLTR.runAction(.group([
                .scale(to: 1, duration: 0.25),
                .fadeIn(duration: 0.25)
            ]))
            sceneViewLTR.scene.rootNode.addChildNode(nodeLTR)
            translationNodesLTR.append(nodeLTR)
            blocksByNodeLTR[nodeLTR.name ?? ""] = blockLTR
            addedLTR += 1
        }
        onStatusLTR?("已贴合 \(addedLTR) 个译文；移动约 20 厘米或双击可重新识别")
    }

    private func removeAllAnchorsLTR() {
        for nodeLTR in translationNodesLTR {
            nodeLTR.removeFromParentNode()
        }
        translationNodesLTR.removeAll()
        blocksByNodeLTR.removeAll()
    }

    @objc private func handleTapLTR(_ gestureLTR: UITapGestureRecognizer) {
        guard let sceneViewLTR else { return }
        let locationLTR = gestureLTR.location(in: sceneViewLTR)
        let resultsLTR = sceneViewLTR.hitTest(locationLTR, options: [.searchMode: SCNHitTestSearchMode.all.rawValue])
        for resultLTR in resultsLTR {
            var nodeLTR: SCNNode? = resultLTR.node
            while let currentLTR = nodeLTR {
                if let nameLTR = currentLTR.name, let blockLTR = blocksByNodeLTR[nameLTR] {
                    onTapBlockLTR?(blockLTR)
                    return
                }
                nodeLTR = currentLTR.parent
            }
        }
    }

    @objc private func handleDoubleTapLTR(_ gestureLTR: UITapGestureRecognizer) {
        restartLTR(status: "已清空，正在重新识别…")
    }

    private func renderTextureLTR(sourceLTR: String, translatedLTR: String, widthLTR: CGFloat) -> UIImage {
        let targetWidthLTR: CGFloat = 560
        let insetLTR: CGFloat = 24
        let textRectLTR = CGRect(x: insetLTR, y: insetLTR, width: targetWidthLTR - insetLTR * 2, height: 400)
        let sourceAttrsLTR: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 22, weight: .medium),
            .foregroundColor: UIColor.white.withAlphaComponent(0.62)
        ]
        let targetAttrsLTR: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 42, weight: .semibold),
            .foregroundColor: UIColor.white
        ]
        let sourceStringLTR = NSAttributedString(string: sourceLTR, attributes: sourceAttrsLTR)
        let targetStringLTR = NSAttributedString(string: translatedLTR, attributes: targetAttrsLTR)
        let sourceHeightLTR = sourceStringLTR.boundingRect(with: CGSize(width: textRectLTR.width, height: 80), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
        let targetHeightLTR = targetStringLTR.boundingRect(with: CGSize(width: textRectLTR.width, height: 260), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
        let totalHeightLTR = max(120, sourceHeightLTR + targetHeightLTR + insetLTR * 2 + 12)
        let sizeLTR = CGSize(width: targetWidthLTR, height: totalHeightLTR)
        let formatLTR = UIGraphicsImageRendererFormat()
        formatLTR.scale = 1
        formatLTR.opaque = false
        return UIGraphicsImageRenderer(size: sizeLTR, format: formatLTR).image { contextLTR in
            let backgroundLTR = UIBezierPath(roundedRect: CGRect(origin: .zero, size: sizeLTR), cornerRadius: 28)
            UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 0.82).setFill()
            backgroundLTR.fill()
            sourceStringLTR.draw(with: CGRect(x: insetLTR, y: insetLTR, width: textRectLTR.width, height: sourceHeightLTR + 2), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            targetStringLTR.draw(with: CGRect(x: insetLTR, y: insetLTR + sourceHeightLTR + 12, width: textRectLTR.width, height: targetHeightLTR + 2), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
        }
    }
}

struct ARSceneViewLTR: UIViewRepresentable {
    let targetCodeLTR: String
    let modeLTR: ARModeLTR
    let coordinatorLTR: ARSceneCoordinatorLTR

    func makeUIView(context: Context) -> ARSCNView {
        let sceneViewLTR = ARSCNView(frame: .zero)
        sceneViewLTR.scene = SCNScene()
        sceneViewLTR.scene.background.contents = UIColor.clear
        sceneViewLTR.automaticallyUpdatesLighting = true
        sceneViewLTR.autoenablesDefaultLighting = true
        let configurationLTR = ARWorldTrackingConfiguration()
        configurationLTR.worldAlignment = .gravity
        configurationLTR.planeDetection = [.horizontal, .vertical]
        sceneViewLTR.session.run(configurationLTR, options: [.resetTracking, .removeExistingAnchors])
        coordinatorLTR.attachLTR(sceneViewLTR)
        return sceneViewLTR
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        coordinatorLTR.updateTargetLTR(targetCodeLTR, modeLTR: modeLTR)
    }

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: ARSceneCoordinatorLTR) {
        coordinator.detachLTR()
    }

    func makeCoordinator() -> ARSceneCoordinatorLTR {
        coordinatorLTR
    }
}

private struct ARCardLTR: Identifiable {
    let id = UUID()
    let blockLTR: ARTextBlockLTR
}

struct ARLTRScreen: View {
    @EnvironmentObject private var appLTR: AppLTRModel
    @EnvironmentObject private var navigationLTR: NavigationLTRStore
    @EnvironmentObject private var membershipLTR: MembershipLTRStore
    @EnvironmentObject private var themeLTR: ThemeLTRStore
    @Environment(\.colorScheme) private var colorSchemeLTR

    @State private var targetCodeLTR = UserDefaults.standard.string(forKey: "ltrARTargetLanguage") ?? "en"
    @State private var modeLTR: ARModeLTR = .textLTR
    @State private var showTargetPickerLTR = false
    @State private var statusLTR = "正在检查相机与 AR 支持…"
    @State private var arSupportedLTR = true
    @State private var cameraDeniedLTR = false
    @State private var selectedCardLTR: ARCardLTR?
    @State private var coordinatorLTR = ARSceneCoordinatorLTR()
    @State private var quotaCheckedLTR = false

    private var targetLanguageLTR: LanguageLTR {
        LanguageLTRCatalog.normalizedTargetLTR(targetCodeLTR)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if arSupportedLTR && !cameraDeniedLTR {
                ARSceneViewLTR(targetCodeLTR: targetCodeLTR, modeLTR: modeLTR, coordinatorLTR: coordinatorLTR)
                    .ignoresSafeArea()
                LinearGradient(colors: [.black.opacity(0.6), .clear, .clear, .black.opacity(0.72)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            } else {
                unsupportedViewLTR
            }
            VStack(spacing: 0) {
                topBarLTR
                Spacer()
                statusBubbleLTR
                segmentedBarLTR
            }
            .padding(.top, 6)
            if let selectedCardLTR {
                cardOverlayLTR(selectedCardLTR.blockLTR)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showTargetPickerLTR) {
            LanguagePickerLTRSheet(
                titleLTR: "选择 AR 目标语言",
                optionsLTR: LanguageLTRCatalog.targetOptionsLTR,
                selectedCodeLTR: targetCodeLTR
            ) { languageLTR in
                targetCodeLTR = languageLTR.langLTRCode
                UserDefaults.standard.set(targetCodeLTR, forKey: "ltrARTargetLanguage")
                coordinatorLTR.restartLTR(status: "已切换目标语言，正在重新识别…")
            }
        }
        .onAppear {
            coordinatorLTR.cameraFeatureLTR = appLTR.cameraFeatureLTR
            coordinatorLTR.onStatusLTR = { valueLTR in
                statusLTR = valueLTR
            }
            coordinatorLTR.onTapBlockLTR = { blockLTR in
                selectedCardLTR = ARCardLTR(blockLTR: blockLTR)
            }
            checkSupportLTR()
        }
        .onDisappear {
            coordinatorLTR.detachLTR()
        }
        .task {
            guard !quotaCheckedLTR else { return }
            quotaCheckedLTR = true
            if !membershipLTR.consumeLTR(.arLTR) {
                membershipLTR.presentPaywallLTR(sourceLTRValue: "ar")
                navigationLTR.popLTR()
            }
        }
    }

    private var topBarLTR: some View {
        HStack(spacing: 10) {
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
                showTargetPickerLTR = true
            } label: {
                HStack(spacing: 6) {
                    Text("自动检测")
                    Image(systemName: "arrow.right")
                    Text("\(targetLanguageLTR.langLTRFlag) \(targetLanguageLTR.langLTRName)")
                    Image(systemName: "chevron.down")
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(.plain)
            Spacer()
            Button {
                coordinatorLTR.restartLTR(status: "已清空，正在重新识别…")
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.ultraThinMaterial, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("重新识别")
        }
        .padding(.horizontal, 18)
    }

    private var statusBubbleLTR: some View {
        Text(statusLTR)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.white.opacity(0.9))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(.black.opacity(0.42), in: Capsule())
            .padding(.horizontal, 28)
            .padding(.bottom, 8)
    }

    private var segmentedBarLTR: some View {
        HStack(spacing: 5) {
            ForEach(ARModeLTR.allCases) { modeLTRValue in
                Button {
                    modeLTR = modeLTRValue
                    coordinatorLTR.updateTargetLTR(targetCodeLTR, modeLTR: modeLTRValue)
                    coordinatorLTR.restartLTR(status: modeLTRValue == .textLTR ? "切换到文本模式，正在重新识别…" : "切换到物体模式，正在识别物体…")
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: modeLTRValue.symbolLTR)
                        Text(modeLTRValue.titleLTR)
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(modeLTR == modeLTRValue ? .black : .white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(modeLTR == modeLTRValue ? .white : .white.opacity(0.14), in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.bottom, 12)
    }

    private func cardOverlayLTR(_ blockLTR: ARTextBlockLTR) -> some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea().onTapGesture { selectedCardLTR = nil }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("识别结果")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        UIPasteboard.general.string = blockLTR.translatedLTR
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 13))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    Button {
                        selectedCardLTR = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
                Text(blockLTR.textLTR)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
                Text(blockLTR.translatedLTR)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(.white)
                HStack(spacing: 6) {
                    Image(systemName: "hand.tap")
                    Text("长按文字可复制，双击画面重新识别")
                }
                .font(.system(size: 9))
                .foregroundStyle(.white.opacity(0.45))
            }
            .padding(18)
            .frame(maxWidth: 330)
            .background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 30)
        }
        .onLongPressGesture {
            UIPasteboard.general.string = blockLTR.textLTR
        }
    }

    private var unsupportedViewLTR: some View {
        VStack(spacing: 15) {
            Image(systemName: cameraDeniedLTR ? "camera.fill" : "arkit")
                .font(.system(size: 44, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text(cameraDeniedLTR ? "无法访问相机" : "当前设备不支持 AR 相机")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.white)
            Text(cameraDeniedLTR ? "请在系统设置中允许访问相机，或使用普通相机翻译。" : "你可以使用普通相机拍照，同样可以翻译图片中的文字。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.68))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            if cameraDeniedLTR {
                Button("前往设置") {
                    if let urlLTR = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(urlLTR)
                    }
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.white, in: Capsule())
            } else {
                Button("使用相机翻译") {
                    navigationLTR.navigateLTR(.cameraLTR)
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.white, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
    }

    private func checkSupportLTR() {
        guard ARWorldTrackingConfiguration.isSupported else {
            arSupportedLTR = false
            statusLTR = "当前设备不支持 AR 相机"
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            arSupportedLTR = true
            cameraDeniedLTR = false
            statusLTR = "保持稳定，自动识别并贴合译文；双击重新识别"
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { grantedLTR in
                Task { @MainActor in
                    cameraDeniedLTR = !grantedLTR
                    arSupportedLTR = grantedLTR
                    statusLTR = grantedLTR ? "保持稳定，自动识别并贴合译文；双击重新识别" : "无相机权限，请在系统设置中开启相机权限"
                }
            }
        default:
            arSupportedLTR = false
            cameraDeniedLTR = true
            statusLTR = "无相机权限，请在系统设置中开启相机权限"
        }
    }
}
