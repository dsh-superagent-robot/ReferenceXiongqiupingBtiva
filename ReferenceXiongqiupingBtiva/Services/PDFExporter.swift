import Foundation
import UIKit

enum PDFExporter {
    enum ExportError: LocalizedError {
        case empty
        case writeFailed

        var errorDescription: String? {
            switch self {
            case .empty: return "没有可导出的翻译记录。"
            case .writeFailed: return "PDF 导出失败，请稍后重试。"
            }
        }
    }

    static func export(records: [TranslationRecord], title: String) throws -> URL {
        guard !records.isEmpty else { throw ExportError.empty }

        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let contentWidth = pageRect.width - margin * 2
        let titleFont = UIFont.systemFont(ofSize: 22, weight: .bold)
        let headingFont = UIFont.systemFont(ofSize: 12, weight: .semibold)
        let bodyFont = UIFont.systemFont(ofSize: 13)
        let metaFont = UIFont.systemFont(ofSize: 10)

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextCreator as String: "实时翻译",
            kCGPDFContextAuthor as String: "实时翻译",
            kCGPDFContextTitle as String: title
        ]

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        let data = renderer.pdfData { context in
            var cursorY: CGFloat = 0
            var pageNumber = 1

            func beginPage() {
                context.beginPage()
                cursorY = margin
                let header = "\(title)  ·  第 \(pageNumber) 页"
                let headerAttributes: [NSAttributedString.Key: Any] = [
                    .font: metaFont,
                    .foregroundColor: UIColor.gray
                ]
                header.draw(at: CGPoint(x: margin, y: 22), withAttributes: headerAttributes)
                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: 40))
                line.addLine(to: CGPoint(x: pageRect.width - margin, y: 40))
                UIColor(white: 0.85, alpha: 1).setStroke()
                line.lineWidth = 0.5
                line.stroke()
            }

            func ensureSpace(_ height: CGFloat) {
                if cursorY + height > pageRect.height - margin {
                    pageNumber += 1
                    beginPage()
                }
            }

            beginPage()

            let titleAttributes: [NSAttributedString.Key: Any] = [.font: titleFont, .foregroundColor: UIColor.black]
            let titleRect = (title as NSString).boundingRect(
                with: CGSize(width: contentWidth, height: 200),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: titleAttributes,
                context: nil
            )
            (title as NSString).draw(in: CGRect(x: margin, y: cursorY, width: contentWidth, height: titleRect.height), withAttributes: titleAttributes)
            cursorY += titleRect.height + 22

            for (index, record) in records.enumerated() {
                let languageTitle = "\(index + 1). \(record.languagePairTitle)"
                let headingAttributes: [NSAttributedString.Key: Any] = [.font: headingFont, .foregroundColor: UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)]
                ensureSpace(60)
                (languageTitle as NSString).draw(at: CGPoint(x: margin, y: cursorY), withAttributes: headingAttributes)
                cursorY += 20

                cursorY = drawBlock(
                    title: "原文",
                    text: record.sourceText,
                    font: bodyFont,
                    color: UIColor(white: 0.2, alpha: 1),
                    x: margin,
                    y: cursorY,
                    width: contentWidth,
                    ensureSpace: ensureSpace
                )
                cursorY = drawBlock(
                    title: "译文",
                    text: record.targetText,
                    font: bodyFont,
                    color: UIColor.black,
                    x: margin,
                    y: cursorY,
                    width: contentWidth,
                    ensureSpace: ensureSpace
                )

                if let transliteration = record.transliteration, !transliteration.isEmpty {
                    cursorY = drawBlock(
                        title: "音译",
                        text: transliteration,
                        font: metaFont,
                        color: UIColor(white: 0.45, alpha: 1),
                        x: margin,
                        y: cursorY,
                        width: contentWidth,
                        ensureSpace: ensureSpace
                    )
                }

                cursorY += 12
                let separator = UIBezierPath()
                separator.move(to: CGPoint(x: margin, y: cursorY))
                separator.addLine(to: CGPoint(x: pageRect.width - margin, y: cursorY))
                UIColor(white: 0.9, alpha: 1).setStroke()
                separator.lineWidth = 0.5
                separator.stroke()
                cursorY += 18
            }
        }

        let safeTitle = title.replacingOccurrences(of: "/", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeTitle).pdf")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            throw ExportError.writeFailed
        }
    }

    private static func drawBlock(
        title: String,
        text: String,
        font: UIFont,
        color: UIColor,
        x: CGFloat,
        y: CGFloat,
        width: CGFloat,
        ensureSpace: (CGFloat) -> Void
    ) -> CGFloat {
        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9, weight: .semibold),
            .foregroundColor: UIColor.gray
        ]
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        let labelHeight: CGFloat = 14
        let textRect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes,
            context: nil
        )
        ensureSpace(labelHeight + textRect.height + 10)
        (title as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: labelAttributes)
        (text as NSString).draw(
            in: CGRect(x: x, y: y + labelHeight, width: width, height: textRect.height + 2),
            withAttributes: attributes
        )
        return y + labelHeight + textRect.height + 12
    }
}
