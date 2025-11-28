//
//  NewFileView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import SwiftUI
import VisionKit

struct NewFileView: View {
    
    // MARK: Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: StateObject
    
    @StateObject private var viewModel: ViewModel
    
    init(scan: VNDocumentCameraScan) {
        let vm = ViewModel(scan: scan)
        _viewModel = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.background.ignoresSafeArea()
                VStack {
                    if let data = viewModel.pdfData {
                        TextField("enter name", text: $viewModel.fileName)
                            .font(.system(size: 16, weight: .bold))
                            .padding(.vertical, 10)
                            .padding(.horizontal, 16)
                            .cardBackground()
                        
                        PDFKitView(pdfData: data)
                            .cornerRadius(20)
                        saveButton
                    } else {
                        Text("Converting to pdf...")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .navigationTitle("New file")
                .navigationBarTitleDisplayMode(.inline)
            }
            .toolbar { dismissButton }
        }
    }
}

extension NewFileView {
    private var dismissButton: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button("Close", action: { dismiss()} )
        }
    }
    
    private var saveButton: some View {
        Button(action: {
            viewModel.saveDocument()
            dismiss()
        }) {
            Text("Save")
                .foregroundStyle(.white)
                .font(.system(size: 16, weight: .semibold))
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(Color.accent)
                .cornerRadius(16)
        }
        .disabled(viewModel.fileName.isEmpty)
        .opacity(viewModel.fileName.isEmpty ? 0.7 : 1)
        .padding()
    }
}
