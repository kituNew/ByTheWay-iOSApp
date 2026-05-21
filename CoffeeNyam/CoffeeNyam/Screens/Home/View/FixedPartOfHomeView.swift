//
//  FixedPartOfHomeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 26.11.2025.
//

import SwiftUI

struct FixedPartOfHomeView: View {
    @EnvironmentObject var coordinator: Coordinator
    var isDisactiveMenu: Bool
    
    var body: some View {
        HStack {
            Image("CoffeeLogo")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: MenuViewModel.isPad ? 64 : 32)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.leading, 16)
                .padding(.trailing, 8)
            
            CircleButton(size: MenuViewModel.isPad ? 80 : 50, image: "person.fill", pointer: 1.2) {
                coordinator.push(.profile)
            }
            .disabled(isDisactiveMenu)
            .accessibilityIdentifier("home.profileButton")
            .padding(.trailing, 16)
        }
    }
    
    private struct CircleButton: View {
        var size: CGFloat = 64
        var image: String
        var pointer: Double = 1
        var action: () -> Void

        var body: some View {
            Button(action: action) {
                ZStack {
                    Circle()
                        .fill(Color.brandGreen)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.02),
                                    Color.white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(size * 0.02)

                    Image(systemName: image)
                        .font(.system(size: size * 0.34 * pointer, weight: .semibold))
                        .foregroundStyle(Color.white)
                }
                .frame(width: size, height: size)
            }
            .buttonStyle(.plain)
        }
    }
}
