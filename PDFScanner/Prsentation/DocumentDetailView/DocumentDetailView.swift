//
//  DocumentDetailView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 24.11.2025.
//

import SwiftUI
import PDFKit
import PencilKit

struct DocumentDetailView: View {
    
    // MARK: Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: StateObject
    
    @StateObject private var viewModel: ViewModel
    
    // MARK: State
    
    @State private var isOpen = false
    @State private var drawing = PKDrawing()
    @State private var pdfViewSize: CGSize = .zero
    @State private var signaturePosition: CGPoint = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
    @State private var signatureSize: CGSize = CGSize(width: 100, height: 100)
    
    init(document: Document) {
        let vm = ViewModel(document: document)
        _viewModel = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                if let _ = viewModel.pdfData {
                    documentView
                    signatureMarker
                } else {
                    ProgressView()
                }
            }
            .ignoresSafeArea()
            .navigationTitle(viewModel.document.name)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $isOpen) {
                PDFKitView(pdfData: viewModel.pdfData ?? Data())
            }
            .onAppear {
                guard let pdfData = viewModel.pdfData else { return }
                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(viewModel.document.name).pdf")
                do {
                    try pdfData.write(to: tempURL)
                    DispatchQueue.main.async {
                        self.viewModel.shareURL = tempURL
                    }
                } catch {
                    
                }
            }
            .toolbar {
                shareButton
                deleteButton
                closeButton
                editorMenu
            }
            .alert("New file name", isPresented: $viewModel.isShowAlert) {
                TextField("title", text: $viewModel.newFileName)
                    .submitLabel(.done)
                Button("Cancel", role: .cancel) { }
                Button("Save", action: { viewModel.updateFileName() })
            } message: {
                Text("Set new name for your file.")
            }
            .sheet(isPresented: $viewModel.isOpenActivityView) {
                if let url = viewModel.shareURL {
                    ActivityView(activityItems: [url])
                }
            }
            .sheet(isPresented: $viewModel.isShowCreateSignatureView, content: {
                CreateSignatureView(selectedSignature: $viewModel.selectedSignatureImageData)
            })
        }
    }
    
    private func saveDrawingOnPDF() {
        guard let pdfData = viewModel.pdfData,
              let pdfDocument = PDFDocument(data: pdfData),
              let page = pdfDocument.page(at: 0),
              pdfViewSize.width > 0,
              pdfViewSize.height > 0 else { return }
        
        let pageBounds = page.bounds(for: .mediaBox)
        let pageWidth = pageBounds.width
        let pageHeight = pageBounds.height
        
        UIGraphicsBeginImageContextWithOptions(pageBounds.size, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        context.saveGState()
        context.translateBy(x: 0, y: pageHeight)
        context.scaleBy(x: 1, y: -1)
        page.draw(with: .mediaBox, to: context)
        context.restoreGState()
        
        let scaleX = pageWidth / pdfViewSize.width
        let scaleY = pageHeight / pdfViewSize.height
        
        let centerX_pdf = signaturePosition.x * scaleX
        let centerY_pdf = signaturePosition.y * scaleY
        
        let width_pdf = signatureSize.width * scaleX
        let height_pdf = signatureSize.height * scaleY
        
        let signatureRect = CGRect(
            x: centerX_pdf - width_pdf / 2,
            y: centerY_pdf - height_pdf / 2,
            width: width_pdf,
            height: height_pdf
        )
        
        if let data = viewModel.selectedSignatureImageData,
           let signature = UIImage(data: data) {
            signature.draw(in: signatureRect)
        }
        
        let canvasImage = drawing.image(
            from: CGRect(origin: .zero, size: pdfViewSize),
            scale: 1
        )
        canvasImage.draw(
            in: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        )
        
        if let combined = UIGraphicsGetImageFromCurrentImageContext(),
           let newPage = PDFPage(image: combined) {
            let newDocument = PDFDocument()
            newDocument.insert(newPage, at: 0)
            viewModel.pdfData = newDocument.dataRepresentation()
        }
    }
}

extension DocumentDetailView {
    
    private var shareButton: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("", systemImage: "square.and.arrow.up") {
                viewModel.openActivityView()
            }
        }
    }
    
    private var deleteButton: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: {
                CoreDataService.shared.deleteCode(viewModel.document)
                dismiss()
            }) {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
        }
    }
    
    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
            }
        }
    }
    
    private var editorMenu: some ToolbarContent {
        ToolbarItem(placement: .bottomBar) {
            if viewModel.selectedSignatureImageData == nil {
                Menu("Actions") {
                    Button(action: { viewModel.showCreateSignatureView() }) {
                        Label("Add signature", systemImage: "signature")
                    }
                    
                    Button(action: { viewModel.isShowAlert = true }) {
                        Label("Rename", systemImage: "pencil")
                    }
                }
            } else {
                Button("Set") {
                    saveDrawingOnPDF()
                    viewModel.selectedSignatureImageData = nil
                }
            }
        }
    }
    
    @ViewBuilder private var documentView: some View {
        if let data = viewModel.pdfData {
            GeometryReader { geo in
                PDFKitView(pdfData: data)
                    .onAppear { pdfViewSize = geo.size }
                    .onChange(of: geo.size) { pdfViewSize = $0 }
            }
        }
    }
    
    @ViewBuilder private var signatureMarker: some View {
        if let imageData = viewModel.selectedSignatureImageData,
           let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .frame(width: signatureSize.width, height: signatureSize.height)
                .scaledToFit()
                .position(signaturePosition)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            signaturePosition = value.location
                        }
                )
                .gesture(
                    MagnificationGesture()
                        .onChanged { scale in
                            signatureSize = CGSize(width: 100 * scale, height: 100 * scale)
                        }
                )
        }
    }
}
