//
//  HomeView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import SwiftUI
struct HomeView: View {
    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    featureCards
                    NavigationLink {
                        RegisterKidView()
                    } label: {
                        actionButton
                    }
                    .buttonStyle(.plain)

                    Text("Keep your kids details safe and ready when you need them.")
                        .font(.custom("Avenir Next", size: 14))
                        .foregroundColor(Color(NSColor.labelColor))
                        .padding(.top, 4)
                }
                .padding(24)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image("kiddo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                Text("Kiddo")
                    .font(.custom("Avenir Next", size: 36).weight(.bold))
                    .foregroundColor(Color(NSColor.labelColor))
            }
            
            Text("A calm place for kid registration")
                .font(.custom("Avenir Next", size: 16))
                .foregroundColor(Color(NSColor.labelColor))
        }
        .padding(.top, 16)
    }

    private var featureCards: some View {
        VStack(spacing: 14) {
            infoCard(
                title: "Quick entry",
                subtitle: "Register kids in seconds",
                color: Color(red: 250/255, green: 205/255, blue: 62/255),
                icon: "link.badge.plus"
            )
            infoCard(
                title: "Allergies",
                subtitle: "Track critical details",
                color: Color(red: 47/255, green: 163/255, blue: 228/255),
                icon: "exclamationmark.triangle"
                
            )
            infoCard(
                title: "Always ready",
                subtitle: "Access saved profiles",
                color: Color(red: 126/255, green: 154/255, blue: 48/255),
                icon:  "hand.raised"
            )
        }
    }

    private func infoCard(title: String, subtitle: String, color: Color, icon: String) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(width: 54, height: 54)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(.black)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.custom("Avenir Next", size: 16).weight(.semibold))
                    .foregroundColor(.black.opacity(0.8))
                Text(subtitle)
                    .font(.custom("Avenir Next", size: 13))
                    .foregroundColor(.black.opacity(0.6))
            }

            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.6), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 6)
        )
    }

    private var actionButton: some View {
        HStack {
            Text("Register a Kid")
                .font(.custom("Avenir Next", size: 16).weight(.semibold))
            Spacer()
            Image(systemName: "arrow.right")
        }
        .foregroundColor(.white)
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(red: 0.21, green: 0.48, blue: 0.75))
                .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)
        )
    }
}

#Preview {
    HomeView()
}
