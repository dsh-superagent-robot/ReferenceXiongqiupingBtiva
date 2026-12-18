// Architecture: MicrokernelModules
// Layer: Application

import Foundation
import UIKit
import CoreText

struct PDFTranslationGroupLTR: Sendable {
    let languagePairTitleLTR: String
    let pdfTranslationsLTR: [String]
    let sourceTextLTR: [String]
    let targetTextLTR: [String]
}

enum PDFLTRExporter {
    static func exportLTR(groupLTRValue: PDFTranslationGroupLTR, titleLTRValue: String) throws -> URL {
        let pageRectLTR = CGRect(x: 0, y: 0, width: 595, height: 842)
        let formatLTRValue = UIGraphicsPDFRendererFormat()
        formatLTRValue.documentInfo = [
            kCGPDFContextCreator as String: "实时翻译",
            kCGPDFContextAuthor as String: "实时翻译",
            kCGPDFContextTitle as String: titleLTRValue
        ]
        let rendererLTRValue = UIGraphicsPDFRenderer(bounds: pageRectLTR, format: formatLTRValue)
        let fileNameLTR = sanitizedFileNameLTR(titleLTRValue) + ".pdf"
        let fileURLTR = FileManager.default.temporaryDirectory.appendingPathComponent(fileNameLTR)
        let dataLTRValue = rendererLTRValue.pdfData { contextLTR in
            let marginLTR: CGFloat = 44
            let contentWidthLTR = pageRectLTR.width - marginLTR * 2
            var cursorLTR: CGFloat = 0
            func newPageLTR() {
                contextLTR.beginPage()
                cursorLTR = marginLTR
            }
            func drawLTR(_ textLTR: String, fontLTR: UIFont, colorLTR: UIColor = .black, spacingLTR: CGFloat = 6) {
                let paragraphLTR = NSMutableParagraphStyle()
                paragraphLTR.lineSpacing = 4
                let attributesLTR: [NSAttributedString.Key: Any] = [
                    .font: fontLTR,
                    .foregroundColor: colorLTR,
                    .paragraphStyle: paragraphLTR
                ]
                let attributedLTR = NSAttributedString(string: textLTR, attributes: attributesLTR)
                let boundingLTR = attributedLTR.boundingRect(
                    with: CGSize(width: contentWidthLTR, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    context: nil
                )
                if cursorLTR + boundingLTR.height + spacingLTR > pageRectLTR.height - marginLTR {
                    newPageLTR()
                }
                attributedLTR.draw(
                    with: CGRect(x: marginLTR, y: cursorLTR, width: contentWidthLTR, height: boundingLTR.height + 2),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    context: nil
                )
                cursorLTR += boundingLTR.height + spacingLTR
            }
            newPageLTR()
            drawLTR("实时翻译", fontLTR: .systemFont(ofSize: 26, weight: .bold), spacingLTR: 10)
            drawLTR(groupLTRValue.languagePairTitleLTR, fontLTR: .systemFont(ofSize: 13, weight: .medium), colorLTR: .darkGray, spacingLTR: 18)
            for indexLTR in 0..<min(groupLTRValue.pdfTranslationsLTR.count, groupLTRValue.sourceTextLTR.count) {
                drawLTR("原文 \(indexLTR + 1)", fontLTR: .systemFont(ofSize: 12, weight: .semibold), colorLTR: UIColor(red: 0, green: 0.478, blue: 1, alpha: 1), spacingLTR: 3)
                drawLTR(groupLTRValue.sourceTextLTR[indexLTR], fontLTR: .systemFont(ofSize: 15), spacingLTR: 6)
                drawLTR("译文", fontLTR: .systemFont(ofSize: 12, weight: .semibold), colorLTR: UIColor(red: 0, green: 0.478, blue: 1, alpha: 1), spacingLTR: 3)
                drawLTR(indexLTR < groupLTRValue.targetTextLTR.count ? groupLTRValue.targetTextLTR[indexLTR] : "", fontLTR: .systemFont(ofSize: 16, weight: .medium), spacingLTR: 18)
            }
            drawLTR("由实时翻译生成", fontLTR: .systemFont(ofSize: 9), colorLTR: .gray, spacingLTR: 0)
        }
        try dataLTRValue.write(to: fileURLTR, options: .atomic)
        return fileURLTR
    }

    private static func sanitizedFileNameLTR(_ titleLTR: String) -> String {
        let formatterLTR = DateFormatter()
        formatterLTR.dateFormat = "yyyyMMdd-HHmmss"
        let baseLTR = titleLTR.replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return (baseLTR.isEmpty ? "实时翻译" : baseLTR) + "-" + formatterLTR.string(from: Date())
    }
}
