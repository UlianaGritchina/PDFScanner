//
//  HomeViewModel.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 24.11.2025.
//

import Combine
import Foundation
import PDFKit
import VisionKit

extension HomeView {
    @MainActor final class ViewModel: ObservableObject {
        
        // MARK: Private constants
        
        private let coreDataService = CoreDataService.shared
        
        // MARK: Published
        
        @Published var isOpenScannerView = false
        @Published var isOpenDocumentDetailView = false
        @Published var scannedImagesData: [Data?] = []
        @Published var savedDocuments: [Document]?
        @Published var selectedDocument: Document?
        @Published var isOpenActivityView = false
        @Published var shareURL: URL?
        @Published var isOpenNewFileView = false
        @Published var scan: VNDocumentCameraScan?
        @Published var isFetchingDocuments = false
        @Published var isOpenPaywall = false
        
        init() {
            fetchSavedDocuments()
        }
        
        var isShowingDocuments: Bool {
            !isFetchingDocuments && !(savedDocuments?.isEmpty ?? true)
        }
        
        // MARK: Public methods
        
        func fetchSavedDocuments(newFileViewDismissed: Bool = false) {
            isFetchingDocuments = true
            Task {
                do {
                    savedDocuments = try await coreDataService.fetchSavedCodes()?.reversed()
                    isFetchingDocuments = false
                    isOpenPaywall = savedDocuments?.count ?? 0 == 1 && newFileViewDismissed
                } catch {
                    isFetchingDocuments = false
                }
            }
        }
        
        func openScannerView() {
            isOpenScannerView = true
        }
        
        func openDocumentDetailView(document: Document) {
            selectedDocument = document
            isOpenDocumentDetailView = true
        }
        
        func share(document: Document) {
            let pdfData = document.makePDF()
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(document.name).pdf")
            do {
                try pdfData.write(to: tempURL)
                DispatchQueue.main.async {
                    self.shareURL = tempURL
                    self.isOpenActivityView = true
                }
            } catch { }
        }
        
        func openNewFileView(scan: VNDocumentCameraScan) {
            self.scan = scan
            isOpenNewFileView = scan.pageCount > 0
        }
    }
}

