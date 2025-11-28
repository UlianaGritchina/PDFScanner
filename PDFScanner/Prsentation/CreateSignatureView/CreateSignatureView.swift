//
//  CreateSignatureView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 25.11.2025.
//

import Combine
import SwiftUI
import PencilKit
import PDFKit

struct CreateSignatureView: View {
    
    // MARK: Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: Binding
    
    @Binding var selectedSignature: Data?
    
    // MARK: StateObject
    
    @StateObject private var viewModel = ViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    Button("Clear") { viewModel.clearCanvas() }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .opacity(viewModel.isShowApplyButton ? 1 : 0)
                    
                    CanvasView(drawing: $viewModel.drawing)
                        .frame(width: 300, height: 300)
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke()
                                .cornerRadius(10)
                        }
                    
                    actionButtons
                    
                    savedSignature
                }
                .padding(.horizontal)
                .animation(.easeIn, value: viewModel.isShowApplyButton)
            }
            .navigationTitle("Create your signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { closeButton }
        }
    }
}

#Preview {
    CreateSignatureView(selectedSignature: .constant(Data()))
}


extension CreateSignatureView {
    
    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
            }
        }
    }
    
    @ViewBuilder private var savedSignature: some View {
        if let savedSignatures = viewModel.savedSignatures, !savedSignatures.isEmpty {
            VStack(alignment: .leading) {
                Text("Saved:")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ForEach(savedSignatures.reversed()) { signature in
                    SignatureRow(signature: signature) {
                        viewModel.delete(signature)
                    }
                    .padding(.top)
                }
            }
            .padding()
            .padding(.bottom, 100)
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.saveSignature()  }) {
                Text("Save")
                    .foregroundStyle(.white)
                    .frame(maxWidth: 700)
                    .padding(.vertical, 10)
                    .font(.headline)
                    .background(Color.green)
                    .cornerRadius(10)
            }
            
            Button(action: {
                selectedSignature = viewModel.drawing.image(from: viewModel.drawing.bounds, scale: UIScreen.main.scale).pngData()
                dismiss()
            }) {
                Text("Apply")
                    .foregroundStyle(.white)
                    .font(.headline)
                    .frame(maxWidth: 700)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
        }
        .opacity(viewModel.isShowApplyButton ? 1 : 0)
    }
    
    struct SignatureRow: View {
        let signature: SignatureMaker
        let deleteSignatureAction: () -> ()
        var body: some View {
            VStack {
                if let uiImage = UIImage(data: signature.imageData) {
                    HStack {
                        Image(uiImage: uiImage)
                            .resizable()
                            .frame(width: 100, height: 100)
                            .scaledToFit()
                        Spacer()
                        
                        Button(action: { deleteSignatureAction() }) {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                    }
                    Divider()
                }
            }
            .padding(.top, 5)
        }
    }
}

