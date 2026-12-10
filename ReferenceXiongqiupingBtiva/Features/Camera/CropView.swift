import SwiftUI
import UIKit
import CoreImage

struct CropView: View {
    @ObservedObject private var theme = ThemeManager.shared
    let image: UIImage
    let sourceLanguage: AppLanguage
    let targetLanguage: AppLanguage
    let onComplete: (UIImage?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var corners: [CGPoint] = [
        CGPoint(x: 0.08, y: 0.08),
        CGPoint(x: 0.92, y: 0.08),
        CGPoint(x: 0.92, y: 0.92),
        CGPoint(x: 0.08, y: 0.92)
    ]
    @State private var activeCorner: Int?
    @State private var dragStart: [CGPoint]?

    var body: some View {
        GeometryReader { geo in
            let topInset: CGFloat = 86
            let bottomInset: CGFloat = 120
            let available = CGSize(
                width: geo.size.width - 32,
                height: geo.size.height - topInset - bottomInset
            )
            let imageRect = aspectFitRect(imageSize: image.size, in: available)
                .offsetBy(dx: 16, dy: topInset)

            ZStack {
                Color.black.ignoresSafeArea()

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: imageRect.width, height: imageRect.height)
                    .position(x: imageRect.midX, y: imageRect.midY)
                    .opacity(0.92)

                quadOverlay(in: imageRect)

                VStack {
                    topBar
                    Spacer()
                    bottomBar
                }
            }
            .onChange(of: geo.size) { _ in }
        }
        .statusBarHidden()
    }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    dismiss()
                    onComplete(nil)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.backward")
                        Text("返回")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .frame(height: 38)
                    .background(Capsule().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(.plain)
                Spacer()
                Text("调整取景范围")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Color.clear.frame(width: 72, height: 38)
            }
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                Text(sourceLanguage.flag)
                Text(sourceLanguage.name)
                    .font(.system(size: 12, weight: .semibold))
                Image(systemName: "arrow.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                Text(targetLanguage.flag)
                Text(targetLanguage.name)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 14)
            .frame(height: 38)
            .background(Capsule().fill(.ultraThinMaterial))
        }
        .padding(.top, 8)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Text("拖动四角，框住需要识别的文字")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Button {
                dismiss()
                onComplete(nil)
            } label: {
                Text("重新拍摄")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, 18)
                    .frame(height: 48)
                    .background(Capsule().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(.plain)
            Button {
                translate()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "text.viewfinder")
                    Text("翻译")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 22)
                .frame(height: 48)
                .background(Capsule().fill(Color(hex: 0x0088FF)))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("cropTranslateButton")
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 16)
    }

    private func quadOverlay(in rect: CGRect) -> some View {
        ZStack {
            Path { path in
                let points = corners.map { point in
                    CGPoint(x: rect.minX + point.x * rect.width, y: rect.minY + point.y * rect.height)
                }
                guard points.count == 4 else { return }
                path.move(to: points[0])
                path.addLine(to: points[1])
                path.addLine(to: points[2])
                path.addLine(to: points[3])
                path.closeSubpath()
            }
            .fill(Color(hex: 0x0088FF).opacity(0.10))

            Path { path in
                let points = corners.map { point in
                    CGPoint(x: rect.minX + point.x * rect.width, y: rect.minY + point.y * rect.height)
                }
                guard points.count == 4 else { return }
                path.move(to: points[0])
                for point in points.dropFirst() { path.addLine(to: point) }
                path.closeSubpath()
            }
            .stroke(Color(hex: 0x0088FF), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))

            // 三分辅助线
            Path { path in
                for index in 1...2 {
                    let x = rect.minX + rect.width * CGFloat(index) / 3
                    path.move(to: CGPoint(x: x, y: rect.minY))
                    path.addLine(to: CGPoint(x: x, y: rect.maxY))
                    let y = rect.minY + rect.height * CGFloat(index) / 3
                    path.move(to: CGPoint(x: rect.minX, y: y))
                    path.addLine(to: CGPoint(x: rect.maxX, y: y))
                }
            }
            .stroke(Color.white.opacity(0.12), lineWidth: 0.6)

            ForEach(Array(corners.enumerated()), id: \.offset) { index, point in
                Circle()
                    .fill(Color.white)
                    .frame(width: activeCorner == index ? 34 : 28, height: activeCorner == index ? 34 : 28)
                    .overlay(Circle().stroke(Color(hex: 0x0088FF), lineWidth: 3))
                    .shadow(color: .black.opacity(0.35), radius: 4, x: 0, y: 2)
                    .position(
                        x: rect.minX + point.x * rect.width,
                        y: rect.minY + point.y * rect.height
                    )
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                if dragStart == nil {
                                    dragStart = corners
                                    activeCorner = index
                                }
                                guard let start = dragStart, index < start.count else { return }
                                let startPoint = start[index]
                                let dx = value.translation.width / max(rect.width, 1)
                                let dy = value.translation.height / max(rect.height, 1)
                                corners[index] = CGPoint(
                                    x: min(1, max(0, startPoint.x + dx)),
                                    y: min(1, max(0, startPoint.y + dy))
                                )
                            }
                            .onEnded { _ in
                                dragStart = nil
                                activeCorner = nil
                            }
                    )
            }
        }
    }

    private func aspectFitRect(imageSize: CGSize, in available: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else {
            return CGRect(origin: .zero, size: available)
        }
        let scale = min(available.width / imageSize.width, available.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        return CGRect(
            x: (available.width - size.width) / 2,
            y: (available.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }

    private func translate() {
        let width = (corners[1].x - corners[0].x) * image.size.width
        let height = (corners[3].y - corners[0].y) * image.size.height
        let cropped: UIImage
        if width <= 10 || height <= 10 {
            cropped = image
        } else {
            cropped = PerspectiveCropper.crop(image: image, corners: corners) ?? image
        }
        dismiss()
        onComplete(cropped)
    }
}

// MARK: - 四边形透视裁剪

enum PerspectiveCropper {
    static func crop(image: UIImage, corners: [CGPoint]) -> UIImage? {
        let normalized = normalize(image)
        guard normalized.cgImage != nil, corners.count == 4 else { return normalized }
        guard let ciImage = CIImage(image: normalized) else { return normalized }

        let width = ciImage.extent.width
        let height = ciImage.extent.height
        // UIKit 的 unit 坐标原点在左上，Core Image 在左下。
        let points = corners.map { point in
            CGPoint(x: point.x * width, y: (1 - point.y) * height)
        }

        let filter = CIFilter(name: "CIPerspectiveCorrection")
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        filter?.setValue(CIVector(cgPoint: points[0]), forKey: "inputTopLeft")
        filter?.setValue(CIVector(cgPoint: points[1]), forKey: "inputTopRight")
        filter?.setValue(CIVector(cgPoint: points[3]), forKey: "inputBottomLeft")
        filter?.setValue(CIVector(cgPoint: points[2]), forKey: "inputBottomRight")

        guard let output = filter?.outputImage else { return normalized }
        let context = CIContext(options: [.useSoftwareRenderer: false])
        guard let cgImage = context.createCGImage(output, from: output.extent) else { return normalized }
        let cropped = UIImage(cgImage: cgImage, scale: normalized.scale, orientation: .up)
        return resize(cropped, maxDimension: max(1000, 500 * UIScreen.main.scale))
    }

    static func normalize(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = false
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    static func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        guard longest > maxDimension else { return image }
        let ratio = maxDimension / longest
        let newSize = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
