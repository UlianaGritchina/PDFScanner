//
//  MainTabView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import SwiftUI

struct MainTabView: View {
    @AppStorage("isShowedOnboarding") var isShowedOnboarding: Bool?
    @State private var isShowOnboarding = false
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label(
                        Tab.documents.rawValue,
                        systemImage: Tab.documents.imageName
                    )
                }
            SettingsView()
                .tabItem {
                    Label(
                        Tab.settings.rawValue,
                        systemImage: Tab.settings.imageName
                    )
                }
        }
        .onAppear {
            isShowOnboarding = !(isShowedOnboarding ?? false)
        }
        .fullScreenCover(isPresented: $isShowOnboarding) {
            OnboardingView()
        }
    }
}

#Preview {
    MainTabView()
}
