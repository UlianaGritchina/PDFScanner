//
//  PDFKitView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 25.11.2025.
//

import SwiftUI
import PDFKit
import VisionKit

struct PDFKitView: UIViewRepresentable {
    let pdfData: Data
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        return pdfView
    }
    
    func updateUIView(_ pdfView: PDFView, context: Context) {
        guard let pdf = PDFDocument(data: pdfData) else { return }
        pdfView.document = pdf
    }
}
