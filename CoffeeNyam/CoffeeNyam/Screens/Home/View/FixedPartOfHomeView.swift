//
//  FixedPartOfHomeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 26.11.2025.
//

import SwiftUI

struct FixedPartOfHomeView: View {
    @EnvironmentObject var coordinator: Coordinator
    
    var body: some View {
        HStack {
            CircleButton(size: 50, image: "heart.fill") {
                coordinator.presentedSheet = .favorites
            }
            .padding(.leading, 16)
            
            Text("По-Пути")
                .font(.system(size: 40, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .center)
            
            CircleButton(size: 50, image: "person.fill", pointer: 1.2) {
                coordinator.presentedSheet = .profile
            }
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
                        .fill(.white)
                        .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0.10),
                                    Color.black.opacity(0.03)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(size * 0.02)

                    Circle()
                        .stroke(Color.black.opacity(0.10), lineWidth: 1)
                        .padding(size * 0.02)

                    Image(systemName: image)
                        .font(.system(size: size * 0.34 * pointer, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.35))
                }
                .frame(width: size, height: size)
            }
            .buttonStyle(.plain)
        }
    }
}
