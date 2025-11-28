//
//  AppToggle.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 28.11.2025.
//

import SwiftUI

struct AppToggle: View {
    @Binding var isOn: Bool
    var body: some View {
        Button(action: { withAnimation { isOn.toggle() }  }) {
            RoundedRectangle(cornerRadius: 20)
                .stroke()
                .frame(width: 39, height: 24)
                .foregroundStyle(isOn ? .accent : .gray)
                .overlay(alignment: isOn ? .trailing : .leading) {
                    Circle()
                        .frame(width: 12)
                        .foregroundStyle(isOn ? .white : .gray)
                        .padding(5)
                }
                .background {
                    if isOn {
                        Color.accent
                            .clipShape(.capsule)
                    }
                }
        }
    }
}

#Preview {
    AppToggle(isOn: .constant(false))
}
