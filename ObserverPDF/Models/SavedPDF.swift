import Foundation
import CoreData

@objc(DocumentEntity)
public class DocumentEntity: NSManagedObject {}

extension DocumentEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DocumentEntity> {
        NSFetchRequest<DocumentEntity>(entityName: "DocumentEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var fileName: String
    @NSManaged public var createdAt: Date
}



struct SavedPDF: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var url: URL
    var createdAt: Date

    var fileExtension: String {
        url.pathExtension.uppercased()
    }
}
