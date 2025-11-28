//
//  SettingsView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 27.11.2025.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationView {
            ZStack {
                background
                ScrollView {
                    VStack(spacing: 30) {
                        premiumButton
                        VStack(spacing: 16) {
                            SettingNavigationButtonView(title: "Privacy Policy")
                            SettingNavigationButtonView(title: "Terms of use")
                            SettingNavigationButtonView(title: "Notifications")
                        }
                    }
                    .padding()
                    .padding(.top)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SettingsView()
}

extension SettingsView {
    private var background: some View {
        GeometryReader { _ in
            ZStack {
                Color.background
                Circle()
                    .frame(width: 2*UIScreen.main.bounds.width)
                    .foregroundStyle(Color.accent)
                    .offset(y: UIScreen.main.bounds.height / 2.8)
                    .offset(x: -UIScreen.main.bounds.width / 2)
            }
            .ignoresSafeArea(edges: .vertical)
        }
    }
    
    private var premiumButton: some View {
        NavigationLink(destination: PaywallView()) {
            ZStack {
                VStack(spacing: 11) {
                    premiumButtonTitle
                    Text("Scan, Edit, Share without limitations")
                        .foregroundStyle(.white)
                        .font(.system(size: 16, weight: .bold))
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accent)
                .cornerRadius(20)
                
                palms
            }
            .frame(maxWidth: UIScreen.main.bounds.width)
        }
    }
    
    private var premiumButtonTitle: some View {
        Text("Unlock premium")
            .fontWeight(.bold)
            .font(.system(size: 32, weight: .bold))
            .overlay(
                RadialGradient(
                    gradient: Gradient(colors: [.lightGold, .gold]),
                    center: .center,
                    startRadius: 10,
                    endRadius: 250
                )
                .mask(
                    Text("Unlock premium")
                        .fontWeight(.bold)
                        .font(.system(size: 32, weight: .bold))
                )
            )
    }
    
    private var palms: some View {
        HStack {
            Image("palm")
                .resizable()
                .frame(width: 60.34, height: 92.04)
                .scaledToFit()
                .rotationEffect(Angle(degrees: 180))
                .offset(y: 30)
            
            Spacer()
            
            Image("palm")
                .resizable()
                .frame(width: 60.34, height: 92.04)
                .scaledToFit()
                .offset(y: -30)
        }
    }
    
    struct SettingNavigationButtonView: View {
        let title: String
        var body: some View {
            HStack {
                Text(title)
                    .foregroundStyle(.black)
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Image("ic_arrow")
                    .resizable()
                    .frame(width: 15, height: 15)
                    .scaledToFit()
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .background(Color.white)
            .cornerRadius(10)
        }
    }
}
