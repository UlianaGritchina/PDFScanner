//
//  OnboardingView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 28.11.2025.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("isShowedOnboarding") var isShowedOnboarding: Bool?
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            background
            VStack {
                header
                Spacer()
                VStack {
                    Spacer()
                    palms
                    Image("onboarding")
                        .resizable()
                        .frame(width: 360, height: 269)
                    Spacer()
                    continueButton
                }
            }
            .padding()
            .padding(.top)
        }
    }
}

#Preview {
    OnboardingView()
}

extension OnboardingView {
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
    
    private var header: some View {
        VStack {
            Text("Welcome to")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(Color.accentSecondary)
            
            Text("Scanner")
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(Color.accent)
        }
    }
    
    private var palms: some View {
        HStack(spacing: .zero) {
            Image("palm2")
                .resizable()
                .frame(width: 60.34, height: 92.04)
                .scaledToFit()
            
            Text("#1 Scanner")
                .font(.system(size: 24, weight: .bold))
                .overlay(
                    RadialGradient(
                        gradient: Gradient(colors: [.lightGold, .gold]),
                        center: .center,
                        startRadius: 30,
                        endRadius: 120
                    )
                    .mask(
                        Text("#1 Scanner")
                            .font(.system(size: 24, weight: .bold))
                    )
                )
            
            Image("palm2")
                .resizable()
                .frame(width: 60.34, height: 92.04)
                .scaledToFit()
                .scaleEffect(x: -1, y: 1)
        }
    }
    
    private var continueButton: some View {
        Button(action: {
            isShowedOnboarding = true
            dismiss()
        }) {
            Text("Continue")
                .foregroundStyle(.white)
                .font(.system(size: 20, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(Color.accentSecondary)
                .cornerRadius(20)
        }
        .padding()
        .padding(.bottom, 40)
    }
}
