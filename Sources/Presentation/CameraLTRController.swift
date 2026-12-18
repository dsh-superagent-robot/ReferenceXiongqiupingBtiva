// Architecture: MicrokernelModules
// Layer: Presentation

import Foundation
import AVFoundation
import UIKit
import SwiftUI

enum CameraLTRState: Equatable {
    case readyLTR
    case accessDeniedLTR
    case noDeviceFoundLTR
    case notDeterminedLTR
}

@MainActor
final class CameraLTRController: ObservableObject {
    @Published private(set) var stateLTR: CameraLTRState = .notDeterminedLTR
    @Published private(set) var flashModeLTR: AVCaptureDevice.FlashMode = .off
    @Published private(set) var isUsingFrontLTR = false
    @Published private(set) var isCapturingLTR = false
    @Published var errorMessageLTR: String?

    let sessionLTR = AVCaptureSession()
    private let photoOutputLTR = AVCapturePhotoOutput()
    private let sessionQueueLTR = DispatchQueue(label: "com.translator.camera.clue.camera")
    private var delegatesLTR: [PhotoCaptureDelegateLTR] = []
    private var isConfiguredLTR = false

    func startLTR() async {
        guard await requestAccessLTR() else {
            stateLTR = .accessDeniedLTR
            return
        }
        stateLTR = .readyLTR
        configureAndStartLTR(useFrontLTR: isUsingFrontLTR)
    }

    func stopLTR() {
        let sessionLTRValue = sessionLTR
        sessionQueueLTR.async {
            if sessionLTRValue.isRunning {
                sessionLTRValue.stopRunning()
            }
        }
    }

    func toggleFlashLTR() {
        switch flashModeLTR {
        case .off: flashModeLTR = .on
        case .on: flashModeLTR = .auto
        case .auto: flashModeLTR = .off
        @unknown default: flashModeLTR = .off
        }
    }

    func flipLTR() {
        isUsingFrontLTR.toggle()
        configureAndStartLTR(useFrontLTR: isUsingFrontLTR)
    }

    func capturePhotoLTR() async -> UIImage? {
        guard stateLTR == .readyLTR, !isCapturingLTR else { return nil }
        isCapturingLTR = true
        defer { isCapturingLTR = false }
        return await withCheckedContinuation { continuationLTR in
            let settingsLTR = AVCapturePhotoSettings()
            if photoOutputLTR.availablePhotoCodecTypes.contains(.jpeg) {
                settingsLTR.flashMode = flashModeLTR
            }
            if photoOutputLTR.supportedFlashModes.contains(flashModeLTR) {
                settingsLTR.flashMode = flashModeLTR
            }
            let delegateLTR = PhotoCaptureDelegateLTR()
            delegatesLTR.append(delegateLTR)
            delegateLTR.completionLTR = { [weak self] imageLTR in
                Task { @MainActor in
                    self?.delegatesLTR.removeAll { $0 === delegateLTR }
                }
                continuationLTR.resume(returning: imageLTR)
            }
            photoOutputLTR.capturePhoto(with: settingsLTR, delegate: delegateLTR)
        }
    }

    private func requestAccessLTR() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuationLTR in
                AVCaptureDevice.requestAccess(for: .video) { grantedLTR in
                    continuationLTR.resume(returning: grantedLTR)
                }
            }
        default:
            return false
        }
    }

    private func configureAndStartLTR(useFrontLTR: Bool) {
        let sessionLTRValue = sessionLTR
        let outputLTRValue = photoOutputLTR
        let isConfiguredLTRValue = isConfiguredLTR
        sessionQueueLTR.async {
            if !isConfiguredLTRValue {
                sessionLTRValue.beginConfiguration()
                sessionLTRValue.sessionPreset = .photo
                sessionLTRValue.commitConfiguration()
            }
            sessionLTRValue.beginConfiguration()
            for inputLTR in sessionLTRValue.inputs {
                sessionLTRValue.removeInput(inputLTR)
            }
            let positionLTR: AVCaptureDevice.Position = useFrontLTR ? .front : .back
            guard let deviceLTR = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: positionLTR),
                  let inputLTR = try? AVCaptureDeviceInput(device: deviceLTR),
                  sessionLTRValue.canAddInput(inputLTR) else {
                sessionLTRValue.commitConfiguration()
                Task { @MainActor in
                    self.stateLTR = .noDeviceFoundLTR
                }
                return
            }
            sessionLTRValue.addInput(inputLTR)
            if !sessionLTRValue.outputs.contains(where: { $0 === outputLTRValue }) {
                if sessionLTRValue.canAddOutput(outputLTRValue) {
                    sessionLTRValue.addOutput(outputLTRValue)
                }
            }
            sessionLTRValue.commitConfiguration()
            if !sessionLTRValue.isRunning {
                sessionLTRValue.startRunning()
            }
            Task { @MainActor in
                self.isConfiguredLTR = true
                if self.stateLTR != .readyLTR {
                    self.stateLTR = .readyLTR
                }
            }
        }
    }
}

final class PhotoCaptureDelegateLTR: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    var completionLTR: (@Sendable (UIImage?) -> Void)?
    private let lockLTR = NSLock()
    private var hasCompletedLTR = false

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        completeLTR(image: error == nil ? photo.fileDataRepresentation().flatMap(UIImage.init(data:)) : nil)
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings, error: Error?) {
        if error != nil {
            completeLTR(image: nil)
        }
    }

    private func completeLTR(image: UIImage?) {
        lockLTR.lock()
        guard !hasCompletedLTR else {
            lockLTR.unlock()
            return
        }
        hasCompletedLTR = true
        lockLTR.unlock()
        completionLTR?(image)
    }
}

struct CameraPreviewLTRView: UIViewRepresentable {
    let sessionLTR: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIViewLTR {
        let viewLTR = CameraPreviewUIViewLTR()
        viewLTR.previewLayerLTR.session = sessionLTR
        viewLTR.previewLayerLTR.videoGravity = .resizeAspectFill
        return viewLTR
    }

    func updateUIView(_ uiView: CameraPreviewUIViewLTR, context: Context) {
        uiView.previewLayerLTR.session = sessionLTR
    }
}

final class CameraPreviewUIViewLTR: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayerLTR: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
}
