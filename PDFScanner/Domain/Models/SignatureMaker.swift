//
//  SignatureMaker.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import Foundation

struct SignatureMaker: Codable, Hashable, Identifiable {
    var id = UUID().uuidString
    let title: String
    let imageData: Data
}
