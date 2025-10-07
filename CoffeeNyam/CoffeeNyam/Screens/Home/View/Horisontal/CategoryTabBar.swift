//
//  CategoryTabBar.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI

struct CategoryTabBar: View {
    let categories: [MenuCategory]
    @Binding var selectedIndex: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(categories.enumerated()), id: \.element.id) { idx, category in
                    let isActive = idx == selectedIndex
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                            selectedIndex = idx
                        }
                    } label: {
                        Text(category.name)
                            .font(.callout.weight(isActive ? .semibold : .regular))
                            .padding(.vertical, 8)
                            .padding(.horizontal, 14)
                            .background(
                                Capsule()
                                    .fill(isActive ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08))
                            )
                            .overlay(
                                Capsule().stroke(isActive ? Color.accentColor : .clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(.ultraThinMaterial) // красивый прилипший верх
    }
}
