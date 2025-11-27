import UIKit

struct PDFGeneratorService {

    static func generate(from images: [UIImage]) -> URL? {
        guard images.count > 0 else { return nil }
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("gen_\(UUID().uuidString).pdf")

        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        do {
            try renderer.writePDF(to: output) { ctx in
                for img in images {
                    ctx.beginPage()
                    let scale = min(pageRect.width / img.size.width,
                                    pageRect.height / img.size.height)
                    let w = img.size.width * scale
                    let h = img.size.height * scale
                    let x = (pageRect.width - w)/2
                    let y = (pageRect.height - h)/2
                    img.draw(in: CGRect(x: x, y: y, width: w, height: h))
                }
            }
            return output
        } catch {
            print("PDF generation from images error: \(error)")
            return nil
        }
    }

    static func generate(fromText text: String) -> URL? {
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("txt_\(UUID().uuidString).pdf")

        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        do {
            try renderer.writePDF(to: output) { ctx in
                ctx.beginPage()
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.lineBreakMode = .byWordWrapping

                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .paragraphStyle: paragraphStyle
                ]

                let attributed = NSAttributedString(string: text, attributes: attributes)
                let inset: CGFloat = 24
                let rect = pageRect.insetBy(dx: inset, dy: inset)
                attributed.draw(in: rect)
            }
            return output
        } catch {
            print("PDF generation from text error: \(error)")
            return nil
        }
    }
}
