import SwiftUI
import PDFKit
import CoreData
import Combine

final class DocumentsViewModel: ObservableObject {

    @Published var documents: [SavedPDF] = []

    private let context = CoreDataManager.shared.context
    private let storageURL: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

    init() {
        loadSaved()
    }
    
    func importFile(at url: URL) {
        let ext = url.pathExtension.lowercased()

        if ["jpg", "jpeg", "png"].contains(ext) {
            if let image = UIImage(contentsOfFile: url.path),
               let pdf = PDFGeneratorService.generate(from: [image]) {
                addDocument(at: pdf)
            }
        } else if ext == "txt" {
            if let text = try? String(contentsOf: url),
               let pdf = PDFGeneratorService.generate(fromText: text) {
                addDocument(at: pdf)
            }
        } else if ext == "pdf" {
            addDocument(at: url)
        } else {
            print("⚠️ Unsupported file: \(ext)")
        }
    }


    // MARK: - Загрузка документов из CoreData

    func loadSaved() {
        let request: NSFetchRequest<DocumentEntity> = DocumentEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            let items = try context.fetch(request)

            self.documents = items.compactMap { entity in
                let url = storageURL.appendingPathComponent(entity.fileName)

                if !FileManager.default.fileExists(atPath: url.path) {
                    context.delete(entity)
                    return nil
                }

                return SavedPDF(
                    id: entity.id,
                    title: entity.title,
                    url: url,
                    createdAt: entity.createdAt
                )
            }

            CoreDataManager.shared.saveContext()

        } catch {
            print("loadSaved error: \(error)")
        }
    }

    // MARK: - Добавление документа

    func addDocument(at url: URL, name: String? = nil) {
        let finalName = makeValidFileName(from: name ?? url.lastPathComponent)

        let dest = storageURL.appendingPathComponent(uniqueFileName(for: finalName))

        do {
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }

            try FileManager.default.copyItem(at: url, to: dest)

            let saved = SavedPDF(
                id: UUID(),
                title: dest.lastPathComponent,
                url: dest,
                createdAt: Date()
            )

            saveToCoreData(saved)
//            documents.insert(saved, at: 0)
            self.loadSaved()
        } catch {
            print("Add doc error: \(error)")
        }
    }

    // MARK: - Удаление

    func removeDocument(_ doc: SavedPDF) {
        try? FileManager.default.removeItem(at: doc.url)

        let request: NSFetchRequest<DocumentEntity> = DocumentEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", doc.id as CVarArg)

        if let results = try? context.fetch(request) {
            for obj in results {
                context.delete(obj)
            }
        }

        CoreDataManager.shared.saveContext()

        documents.removeAll { $0.id == doc.id }
    }

    // MARK: - Merge

    func merge(first: SavedPDF, second: SavedPDF) {
        if let out = PDFMergeService.merge(first: first.url, second: second.url) {
            addDocument(at: out)
        }
    }

    // MARK: - Helpers

    private func saveToCoreData(_ doc: SavedPDF) {
        let entity = DocumentEntity(context: context)
        entity.id = doc.id
        entity.title = doc.title
        entity.fileName = doc.url.lastPathComponent
        entity.createdAt = doc.createdAt
        CoreDataManager.shared.saveContext()
    }

    private func makeValidFileName(from name: String) -> String {
        var n = name
        if !n.lowercased().hasSuffix(".pdf") {
            n += ".pdf"
        }
        return n
    }

    private func uniqueFileName(for name: String) -> String {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension

        var candidate = "\(base).\(ext)"
        var counter = 1

        while FileManager.default.fileExists(
            atPath: storageURL.appendingPathComponent(candidate).path
        ) {
            candidate = "\(base)-\(counter).\(ext)"
            counter += 1
        }

        return candidate
    }
}
