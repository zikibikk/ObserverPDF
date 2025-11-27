import SwiftUI
import PDFKit
import UIKit
import Combine

final class PDFEditorViewModel: ObservableObject {

    @Published var pdfURL: URL?
    @Published var pdfDocument: PDFDocument?

    var tempURL: URL? {
        didSet { loadPDF() }
    }

    init(url: URL? = nil) {
        if let u = url {
            open(url: u)
        }
    }

    // MARK: - Открытие документа

    func open(url: URL) {
        self.pdfURL = url
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent("working.pdf")

        try? FileManager.default.removeItem(at: temp)
        try? FileManager.default.copyItem(at: url, to: temp)

        self.tempURL = temp
    }

    private func loadPDF() {
        guard let t = tempURL else { return }
        self.pdfDocument = PDFDocument(url: t)
    }

    // MARK: - Сохранение во временный файл + обновление UI

    func saveTemp() {
        guard let t = tempURL else { return }
        pdfDocument?.write(to: t)

        if let newDoc = PDFDocument(url: t) {
            DispatchQueue.main.async {
                self.pdfDocument = newDoc
            }
        }
    }

    // MARK: - Удаление страницы

    func removePage(at index: Int) {
        guard let doc = pdfDocument else { return }
        guard index >= 0 && index < doc.pageCount else { return }

        doc.removePage(at: index)
        saveTemp()
    }

    // MARK: - Правильное вращение страницы

    func rotatePage(at index: Int, clockwise: Bool = true) {
        guard
            let doc = pdfDocument,
            let page = doc.page(at: index)
        else { return }

        let size = page.bounds(for: .mediaBox).size
        let thumbnail = page.thumbnail(of: size, for: .mediaBox)
        let rotated = thumbnail.rotate(radians: clockwise ? .pi/2 : -.pi/2)
        guard let newPage = PDFPage(image: rotated) else { return }

        doc.removePage(at: index)
        doc.insert(newPage, at: index)

        saveTemp()
    }
    
    func createPDF(from images: [UIImage]) -> URL? {
        return PDFGeneratorService.generate(from: images)
    }
}
