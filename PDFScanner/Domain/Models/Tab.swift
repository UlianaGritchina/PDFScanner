//
//  Tab.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import Foundation

enum Tab: String {
    case documents = "Documents"
    case scanner = "Scanner"
    case settings = "Settings"
    
    var imageName: String {
        switch self {
        case .scanner:
            "qrcode.viewfinder"
        case .documents:
            "text.document"
        case .settings:
            "gear"
        }
    }
}
