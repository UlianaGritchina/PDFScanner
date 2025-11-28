//
//  CreateSignatureViewModel.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import Combine
import Foundation
import PencilKit
import PDFKit

extension CreateSignatureView {
    @MainActor final class ViewModel: ObservableObject {
        
        // MARK: Published
        
        @Published var drawing = PKDrawing()
        @Published var imageData: Data?
        @Published var savedSignatures: [SignatureMaker]?
        
        init() {
            savedSignatures = KeyChainService.shared.loadArrayFromKeychain(key: "signatures", type: SignatureMaker.self)
        }
        
        // MARK: Computed properties
        
        var isShowApplyButton: Bool {
            drawing.strokes.count > 0
        }
        
        // MARK: Public methods
        
        func saveSignature() {
            if let data = drawing.image(from: drawing.bounds, scale: UIScreen.main.scale).pngData() {
                imageData = data
                let signature = SignatureMaker(title: "title", imageData: data)
                savedSignatures?.append(signature)
                KeyChainService.shared.saveArrayToKeychain(savedSignatures ?? [signature], key: "signatures")
                clearCanvas()
            }
        }
        
        func delete(_ signature: SignatureMaker) {
            savedSignatures?.removeAll(where: { $0.id == signature.id })
            KeyChainService.shared.saveArrayToKeychain(savedSignatures ?? [], key: "signatures")
        }
        
        func clearCanvas() {
            drawing = PKDrawing()
        }
    }
}
