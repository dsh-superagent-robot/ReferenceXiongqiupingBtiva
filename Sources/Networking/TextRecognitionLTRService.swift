// Architecture: MicrokernelModules
// Layer: Domain

import Foundation
import UIKit
import MLKitTextRecognition
import MLKitVision

actor TextRecognitionLTRService {
    func recognizeLTR(imageDataLTRValue: Data) async throws -> [String] {
        guard let imageLTRValue = UIImage(data: imageDataLTRValue) else {
            throw AppLTRError.invalidLTRInput
        }
        let visionImageLTRValue = VisionImage(image: imageLTRValue)
        visionImageLTRValue.orientation = imageOrientationLTR(imageLTRValue.imageOrientation)
        let recognizerLTRValue = TextRecognizer.textRecognizer()
        let linesLTRValue: [String] = try await withCheckedThrowingContinuation { continuationLTR in
            recognizerLTRValue.process(visionImageLTRValue) { recognizedLTR, errorLTR in
                if let errorLTR {
                    continuationLTR.resume(throwing: errorLTR)
                } else if let recognizedLTR {
                    let textLTRValue = recognizedLTR.blocks
                        .map { $0.text }
                        .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                    continuationLTR.resume(returning: textLTRValue)
                } else {
                    continuationLTR.resume(throwing: AppLTRError.emptyLTRTranslation)
                }
            }
        }
        return linesLTRValue
    }

    private func imageOrientationLTR(_ orientationLTRValue: UIImage.Orientation) -> UIImage.Orientation {
        orientationLTRValue
    }
}
