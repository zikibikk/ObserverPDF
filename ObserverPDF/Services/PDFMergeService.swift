import PDFKit


struct PDFMergeService {
    static func merge(first: URL, second: URL) -> URL? {
        guard let doc1 = PDFDocument(url: first),
              let doc2 = PDFDocument(url: second) else { return nil }
        
        
        let result = PDFDocument()
        
        
        for i in 0..<doc1.pageCount {
            if let page = doc1.page(at: i)?.copy() as? PDFPage {
                result.insert(page, at: result.pageCount)
            }
        }
        
        
        for i in 0..<doc2.pageCount {
            if let page = doc2.page(at: i)?.copy() as? PDFPage {
                result.insert(page, at: result.pageCount)
            }
        }
        
        
        let output = FileManager.default.temporaryDirectory
            .appendingPathComponent("merged_\(UUID().uuidString).pdf")
        result.write(to: output)
        return output
    }
}
