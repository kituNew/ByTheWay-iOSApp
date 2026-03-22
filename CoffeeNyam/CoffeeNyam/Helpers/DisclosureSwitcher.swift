//
//  DisclosureSwitcher.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.03.2026.
//

import SwiftUI

struct DisclosureSwitcher<Content: View>: View {
    let icon: String
    let title: String
    var isEnabled: Bool = true

    @Binding var isExpanded: Bool
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 10) {
            Button {
                guard isEnabled else { return }
                withAnimation(.easeInOut(duration: 0.18)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundStyle(Color.brandGreen)

                    Text(title)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.brandGreen)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.brandGreen)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .opacity(isEnabled ? 1 : 0.25)
                }
                .padding(.horizontal, 18)
                .frame(height: 62)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                content()
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 2)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 2)
        .animation(.easeInOut(duration: 0.18), value: isExpanded)
    }
}
