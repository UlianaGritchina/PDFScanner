//
//  CoreDataService.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 25.11.2025.
//

import CoreData

final class CoreDataService {
    
    static let shared = CoreDataService()
    
    private let container: NSPersistentContainer
    
    var savedDocuments: [DocumentEntity] = []
    
    private init() {
        container = NSPersistentContainer(name: "PDFScanner")
        container.loadPersistentStores { description, error in
        }
    }
    
    // MARK: Private methods
    
    private func saveData() {
        do {
            try container.viewContext.save()
        } catch {
            print("Error saving \(error)")
        }
    }
    
    // MARK: Public methods
    
    func fetchSavedCodes() async throws -> [Document]? {
        var documents: [Document] = []
        let request = NSFetchRequest<DocumentEntity>(entityName: "DocumentEntity")
        do {
            savedDocuments = try container.viewContext.fetch(request)
            for documentEntity in savedDocuments {
                let pages = try? JSONDecoder()
                    .decode([Document.Page].self, from: documentEntity.pages ?? Data())
                
                let document = Document(
                    id: documentEntity.id ?? UUID().uuidString,
                    name: documentEntity.name ?? "",
                    dateCreated: documentEntity.dateCreated ?? Date(),
                    pages: pages ?? []
                )
                documents.append(document)
            }
            return documents
        } catch {
            throw error
        }
    }
    
    func saveCode(_ document: Document) {
        let newDocument = DocumentEntity(context: container.viewContext)
        newDocument.id = document.id
        newDocument.name = document.name
        newDocument.dateCreated = document.dateCreated
        let encodedPages = try! JSONEncoder().encode(document.pages)
        newDocument.pages = encodedPages
        saveData()
    }
    
    func deleteCode(_ code: Document) {
        if let codeForDelete = savedDocuments.first(where: {
            $0.id == code.id
        }) {
            container.viewContext.delete(codeForDelete)
            saveData()
        }
    }
    
    func editDocument(updatedDocument: Document) {
        for index in 0..<savedDocuments.count  {
            if updatedDocument.id == savedDocuments[index].id {
                savedDocuments[index].name = updatedDocument.name
            }
        }
        saveData()
    }
}

@objc(DocumentEntity)
public class DocumentEntity: NSManagedObject { }

extension DocumentEntity {
    @NSManaged public var id: String?
    @NSManaged public var name: String?
    @NSManaged public var dateCreated: Date?
    @NSManaged public var pages: Data?
}
