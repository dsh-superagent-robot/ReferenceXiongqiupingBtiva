// Architecture: MicrokernelModules
// Layer: Application

import Foundation

actor CameraLTRFeature: CameraLTRAPI {
    nonisolated let featureLTRIdentifier = "camera"
    nonisolated let featureLTRTitle = "相机翻译"
    nonisolated let featureLTRSummary = "拍摄或选择图片，识别并翻译图片中的文字"
    nonisolated let featureLTRSymbol = "camera.viewfinder"
    nonisolated let featureLTRGroup = "核心功能"

    private let baiduLTRClient: BaiduLTRClient
    private let textRecognitionLTRService: TextRecognitionLTRService
    private let translationLTRService: TranslationLTRService

    init(
        baiduLTRClient: BaiduLTRClient = BaiduLTRClient(),
        textRecognitionLTRService: TextRecognitionLTRService = TextRecognitionLTRService(),
        translationLTRService: TranslationLTRService = TranslationLTRService()
    ) {
        self.baiduLTRClient = baiduLTRClient
        self.textRecognitionLTRService = textRecognitionLTRService
        self.translationLTRService = translationLTRService
    }

    func translateLTRImage(_ imageLTRValue: Data, targetLTRCode: String) async throws -> CameraTranslationLTRResult {
        try await baiduLTRClient.translateImageLTR(imageDataLTRValue: imageLTRValue, targetLTRCode: targetLTRCode)
    }

    func recognizeLTRText(_ imageLTRValue: Data) async throws -> [String] {
        try await textRecognitionLTRService.recognizeLTR(imageDataLTRValue: imageLTRValue)
    }

    func translateRecognizedLTR(
        linesLTRValue: [String],
        targetLTRCode: String
    ) async throws -> TranslationLTRResult {
        try await translationLTRService.translateLTR(
            TranslationLTRRequest(
                requestLTRText: linesLTRValue.joined(separator: "\n"),
                requestLTRSourceCode: "auto",
                requestLTRTargetCode: targetLTRCode,
                requestLTRModel: .volcanoLTR,
                requestLTRPreferOffline: false,
                requestLTRTextSource: "camera"
            )
        )
    }
}
