import Foundation
import AVFoundation
import UIKit
import Combine
import SwiftUI

enum CameraStatus: Equatable {
    case notDetermined
    case ready
    case accessDenied
    case noDeviceFound

    var message: String {
        switch self {
        case .notDetermined: return "正在请求相机权限…"
        case .ready: return ""
        case .accessDenied: return "相机访问被拒绝"
        case .noDeviceFound: return "相机不可用"
        }
    }
}

@MainActor
final class CameraController: NSObject, ObservableObject {
    @Published private(set) var status: CameraStatus = .notDetermined
    @Published var flashMode: AVCaptureDevice.FlashMode = .off
    @Published var isUsingFrontCamera = false
    @Published var isCapturing = false

    let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.referencexqp.camera.session")
    private var captureCompletion: ((UIImage?) -> Void)?
    private var configured = false

    func prepare() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStart()
        case .notDetermined:
            status = .notDetermined
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    guard let self else { return }
                    if granted {
                        self.configureAndStart()
                    } else {
                        self.status = .accessDenied
                    }
                }
            }
        case .denied, .restricted:
            status = .accessDenied
        @unknown default:
            status = .accessDenied
        }
    }

    private func configureAndStart() {
        guard !configured else {
            start()
            return
        }
        configured = true
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device),
                  self.session.canAddInput(input) else {
                self.session.commitConfiguration()
                Task { @MainActor in self.status = .noDeviceFound }
                return
            }

            self.session.addInput(input)
            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }
            self.photoOutput.isHighResolutionCaptureEnabled = true
            self.session.commitConfiguration()
            self.session.startRunning()

            Task { @MainActor in
                self.status = .ready
            }
        }
    }

    func start() {
        guard status == .ready else { return }
        sessionQueue.async { [weak self] in
            guard let self, !self.session.isRunning else { return }
            self.session.startRunning()
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
        }
    }

    func cycleFlash() {
        switch flashMode {
        case .off: flashMode = .on
        case .on: flashMode = .auto
        case .auto: flashMode = .off
        @unknown default: flashMode = .off
        }
    }

    var flashIcon: String {
        switch flashMode {
        case .off: return "bolt.slash.fill"
        case .on: return "bolt.fill"
        case .auto: return "bolt.badge.automatic.fill"
        @unknown default: return "bolt.slash.fill"
        }
    }

    func switchCamera() {
        guard status == .ready else { return }
        let newPosition: AVCaptureDevice.Position = isUsingFrontCamera ? .back : .front
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            for input in self.session.inputs {
                self.session.removeInput(input)
            }
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition),
                  let input = try? AVCaptureDeviceInput(device: device),
                  self.session.canAddInput(input) else {
                self.session.commitConfiguration()
                return
            }
            self.session.addInput(input)
            self.session.commitConfiguration()
            Task { @MainActor in
                self.isUsingFrontCamera = newPosition == .front
            }
        }
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard status == .ready else {
            completion(nil)
            return
        }
        isCapturing = true
        captureCompletion = completion
        let settings = AVCapturePhotoSettings()
        if photoOutput.supportedFlashModes.contains(flashMode) {
            settings.flashMode = flashMode
        }
        settings.photoQualityPrioritization = .quality
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image: UIImage?
        if let data = photo.fileDataRepresentation() {
            image = UIImage(data: data)
        } else {
            image = nil
        }
        Task { @MainActor in
            self.isCapturing = false
            self.captureCompletion?(image)
            self.captureCompletion = nil
        }
    }
}

// MARK: - 预览视图

final class CameraPreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        uiView.previewLayer.session = session
    }
}
