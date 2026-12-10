import Foundation
import UIKit
import Vision

enum OCRError: LocalizedError {
    case network
    case noResult
    case languageNotAvailable
    case imageInvalid
    case requestFailed
    case unsupported

    var errorDescription: String? {
        switch self {
        case .network: return "网络连接不可用，请检查网络后重试。"
        case .noResult: return "没有识别到文字，请调整取景范围后重试。"
        case .languageNotAvailable: return "当前语言暂不支持文字识别，请切换源语言。"
        case .imageInvalid: return "图片无法读取，请重新拍摄或导入。"
        case .requestFailed: return "文字识别失败，请稍后重试。"
        case .unsupported: return "当前设备不支持文字识别。"
        }
    }
}

@MainActor
final class OCRService {
    static let shared = OCRService()

    private init() {}

    func recognize(image: UIImage, language: AppLanguage) async throws -> String {
        guard let cgImage = image.cgImage else { throw OCRError.imageInvalid }
        if LanguageCatalog.offlineSupported.contains(language.code) == false {
            // Vision 仍然可以尝试，但语言不可靠时返回明确错误
            // 这里不直接拦截，交由识别结果判断
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = recognitionLanguages(for: language)
        request.minimumTextHeight = 0.012

        do {
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: image.cgImageOrientation, options: [:])
            try handler.perform([request])
        } catch {
            throw OCRError.requestFailed
        }

        guard let observations = request.results, !observations.isEmpty else {
            throw OCRError.noResult
        }

        let lines = observations.compactMap { observation -> String? in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            return candidate.string
        }

        // 按纵向位置排序，保留自然的阅读顺序
        let sorted = observations.compactMap { observation -> (CGFloat, String)? in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            return (observation.boundingBox.midY, candidate.string)
        }
        .sorted { $0.0 > $1.0 }
        .map(\.1)

        let text = sorted.isEmpty ? lines.joined(separator: "\n") : sorted.joined(separator: "\n")
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw OCRError.noResult }
        return trimmed
    }

    private func recognitionLanguages(for language: AppLanguage) -> [String] {
        switch language.code {
        case "zh", "zh-Hant":
            return ["zh-Hans", "zh-Hant", "en-US"]
        case "en": return ["en-US"]
        case "ja": return ["ja-JP", "en-US"]
        case "ko": return ["ko-KR", "en-US"]
        case "ru": return ["ru-RU", "en-US"]
        case "fr": return ["fr-FR", "en-US"]
        case "de": return ["de-DE", "en-US"]
        case "es": return ["es-ES", "en-US"]
        case "it": return ["it-IT", "en-US"]
        case "pt": return ["pt-BR", "en-US"]
        default: return ["en-US"]
        }
    }
}

extension UIImage {
    var cgImageOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
