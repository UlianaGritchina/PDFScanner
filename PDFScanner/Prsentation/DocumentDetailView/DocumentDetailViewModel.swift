//
//  DocumentDetailViewModel.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 24.11.2025.
//

import Combine
import Foundation

extension DocumentDetailView {
    @MainActor final class ViewModel: ObservableObject {
        
        @Published var document: Document
        @Published var isOpenActivityView = false
        @Published var isShowCanvasView = false
        @Published var isShowCreateSignatureView = false
        @Published var pdfData: Data?
        @Published var shareURL: URL?
        @Published var selectedSignatureImageData: Data?
        @Published var isShowAlert = false
        @Published var newFileName = ""
        
        init(document: Document) {
            self.document = document
            pdfData = document.makePDF()
        }
        
        func openActivityView() {
            guard let pdfData else { return }
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(document.name).pdf")
            do {
                try pdfData.write(to: tempURL)
                DispatchQueue.main.async {
                    self.shareURL = tempURL
                    self.isOpenActivityView = true
                }
            } catch { }
        }
        
        func showCanvasView() {
            isShowCanvasView.toggle()
        }
        
        func showCreateSignatureView() {
            isShowCreateSignatureView = true
        }
        
        func updateFileName() {
            guard !newFileName.isEmpty else { return }
            document.name = newFileName
            CoreDataService.shared.editDocument(updatedDocument: document)
        }
    }
}
