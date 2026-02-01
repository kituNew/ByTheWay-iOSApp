//
//  CategoryTabBarVertical.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 07.10.2025.
//

import SwiftUI

struct CategoryTabBarVertical: View {
    let categories: [MenuCategory]
    let activeID: UUID?
    let onSelect: (UUID) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories, id: \.id) { category in
                    let isActive = category.id == (activeID ?? categories.first?.id)
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            onSelect(category.id)
                        }
                    } label: {
                        CategoryPill(title: category.name, isActive: isActive)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.white)
    }
}

private struct CategoryPill: View {
    let title: String
    let isActive: Bool

    var body: some View {
        let fill = isActive ? Color.secondary.opacity(0.3) : .clear
        
        Text(title)
            .font(.callout.weight(.medium))
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(fill)
            .clipShape(Capsule())
    }
}
