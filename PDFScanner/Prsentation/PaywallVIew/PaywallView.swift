//
//  PaywallView.swift
//  PDFScanner
//
//  Created by Ульяна Гритчина on 28.11.2025.
//

import SwiftUI

struct PaywallView: View {
    @State private var isTrialOn = false
    var body: some View {
        ZStack(alignment: .bottom) {
            background
            ScrollView {
                VStack {
                    imageView
                    subscriptionInfo
                    
                    VStack(spacing: 8) {
                        trialToggle
                        subscribeButton
                    }
                    .padding()
                    privacyPolicy
                }
                .padding(.bottom, 80)
            }
            
        }
        .ignoresSafeArea()
    }
}

#Preview {
    PaywallView()
}

extension PaywallView {
    private var background: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                Color.background
                Color.accent
                    .frame(height: UIScreen.main.bounds.height / 3)
            }
            .ignoresSafeArea(edges: .vertical)
        }
    }
    
    private var imageView: some View {
        Image("rafiki")
            .resizable()
            .frame(maxWidth: .infinity)
            .scaledToFit()
    }
    
    private var subscriptionInfo: some View {
        VStack {
            Text("Unlimited")
                .foregroundStyle(.accent)
                .font(.system(size: 48, weight: .bold))
            
            Text("Access")
                .font(.system(size: 36, weight: .bold))
            
            Text("Get full access for just $4.99/week\nOr proced with limited version")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top)
        }
    }
    
    private var trialToggle: some View {
        HStack {
            Text("Free trial enabled")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.accentSecondary)
            Spacer()
            AppToggle(isOn: $isTrialOn)
        }
        .padding(.horizontal, 24)
        .frame(height: 56)
        .background(Color.lightGray)
        .cornerRadius(20)
    }
    
    private var subscribeButton: some View {
        Button(action: { }) {
            Text("Try free & subscribe")
                .foregroundStyle(.white)
                .font(.system(size: 20, weight: .semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(Color.accentSecondary)
                .cornerRadius(20)
        }
    }
    
    private var privacyPolicy: some View {
        HStack {
            Text("Privacy Policy")
                .frame(width: UIScreen.main.bounds.width / 4)
            Text("Terms of Use")
                .frame(width: UIScreen.main.bounds.width / 4)
            Text("Restore")
                .frame(width: UIScreen.main.bounds.width / 4)
        }
        .font(.system(size: 14))
        .foregroundStyle(.accentSecondary)
        .padding(.bottom, 40)
    }
}
