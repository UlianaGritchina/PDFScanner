//
//  View+Extension.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import SwiftUI

struct CardBackground: ViewModifier {
    let cornerRadius: CGFloat
    let blurRadius: CGFloat
    func body(content: Content) -> some View {
        content
            .background(Color.white.blur(radius: blurRadius))
            .cornerRadius(cornerRadius)
            .shadow(color: .shadow.opacity(0.5), radius: 5, x: 3, y: 5)
    }
}

extension View {
    func cardBackground(cornerRadius: CGFloat = 10, blurRadius: CGFloat = 0) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius, blurRadius: blurRadius))
    }
}
