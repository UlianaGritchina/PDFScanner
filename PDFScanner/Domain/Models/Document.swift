//
//  Document.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 24.11.2025.
//

import Foundation
import UIKit
import PDFKit

struct Document: Identifiable {
    var id = UUID().uuidString
    var name: String = ""
    var dateCreated: Date = Date()
    var pages: [Page]?
    
    init() { }
    
    init(name: String, dateCreated: Date, pages: [Page]? = nil) {
        self.name = name
        self.dateCreated = dateCreated
        self.pages = pages
    }
    
    init(id: String, name: String, dateCreated: Date, pages: [Page]) {
        self.id = id
        self.name = name
        self.dateCreated = dateCreated
        self.pages = pages
    }
    
    var formatedDateCreated: String {
        dateCreated.formatted(date: .numeric, time: .omitted)
    }
    
    struct Page: Codable {
        var index: Int
        var data: Data
    }
}

// MARK: - UIImage extension: remove alpha (flatten)
extension UIImage {
    /// Возвращает копию изображения без альфа-канала, с белым фоном по умолчанию.
    func flattened(background: UIColor = .white) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = self.scale
        format.opaque = true // важно: делаем рендер непрозрачным

        let renderer = UIGraphicsImageRenderer(size: self.size, format: format)
        return renderer.image { ctx in
            // заливка фона
            background.setFill()
            ctx.fill(CGRect(origin: .zero, size: self.size))
            // рисуем исходное изображение поверх
            self.draw(in: CGRect(origin: .zero, size: self.size))
        }
    }

    /// (Опционально) уменьшить большое изображение, чтобы не создавать огромный PDF
    func resized(maxWidth: CGFloat) -> UIImage {
        guard self.size.width > maxWidth else { return self }
        let scale = maxWidth / self.size.width
        let newSize = CGSize(width: self.size.width * scale, height: self.size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = self.scale
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

extension Document {
    func makePDF() -> Data {
        guard let pages = pages, !pages.isEmpty else { return Data() }

        let pdfData = NSMutableData()
        UIGraphicsBeginPDFContextToData(pdfData, .zero, nil)

        for page in pages.sorted(by: { $0.index < $1.index }) {
            guard let image = UIImage(data: page.data)?.resized(maxWidth: 595.2).flattened() else { continue }

            let bounds = CGRect(origin: .zero, size: image.size)
            UIGraphicsBeginPDFPageWithInfo(bounds, nil)
            image.draw(in: bounds)
        }

        UIGraphicsEndPDFContext()
        return pdfData as Data
    }
}
