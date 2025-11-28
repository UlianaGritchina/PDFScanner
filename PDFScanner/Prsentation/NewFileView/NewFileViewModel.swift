//
//  NewFileViewModel.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import Combine
import Foundation
import PDFKit
import VisionKit

extension NewFileView {
    @MainActor final class ViewModel: ObservableObject {
        
        private let coreDataService = CoreDataService.shared
        
        // MARK: Published
        
        @Published var fileName: String = ""
        @Published var document: Document?
        @Published var pdfData: Data?
        
        init(scan: VNDocumentCameraScan) {
            createDocument(scan: scan)
        }
        
        // MARK: Private methods
        
        private func createDocument(scan: VNDocumentCameraScan) {
            Task.detached(priority: .high) {
                var pages: [Document.Page] = []
                
                for pageIndex in 0..<scan.pageCount {
                    guard
                        let pageImageData = scan.imageOfPage(at: pageIndex).jpegData(compressionQuality: 0.7)
                    else { return }
                    
                    let documentPage = Document.Page(index: pageIndex, data: pageImageData)
                    pages.append(documentPage)
                }
                DispatchQueue.main.async {
                    self.document = Document(name: "", dateCreated: Date(), pages: pages)
                    self.pdfData = self.document?.makePDF()
                }
            }
        }
        
        // MARK: Public methods
        
        func saveDocument() {
            guard var document else { return }
            document.name = fileName
            coreDataService.saveCode(document)
        }
    }
}
