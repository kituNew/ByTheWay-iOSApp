//
//  CollapsiblePromoStrip.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 22.10.2025.
//

import SwiftUI

struct PromoTile: Identifiable {
    let id: Int
    let title: String
    let systemImage: String
}

struct CollapsiblePromoStrip: View {
    let collapseProgress: CGFloat
    var onHeightMeasured: (CGFloat) -> Void = { _ in }

    let items: [MenuItem]
    let onAdd: (MenuItem) -> Void
    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    @Binding var itemsCart: OrderedMap<MenuItem, Int>

    @State private var contentHeight: CGFloat = 0

    var body: some View {
        let visible = max(0, min(1, 1 - collapseProgress))
        let height = contentHeight * visible

        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(items) { item in
                        MenuItemTile(
                            item: item,
                            onAdd: onAdd,
                            addToCart: addToCart,
                            itemCart: itemCart,
                            itemsCart: $itemsCart
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    GeometryReader { g in
                        Color.clear
                            .onAppear {
                                if contentHeight != g.size.height {
                                    contentHeight = g.size.height
                                    onHeightMeasured(g.size.height)
                                }
                            }
                            .onChange(of: g.size.height) { _, new in
                                if contentHeight != new {
                                    contentHeight = new
                                    onHeightMeasured(new)
                                }
                            }
                    }
                )
            }
            .frame(height: max(0, height), alignment: .top)
            .opacity(visible)
            .scaleEffect(x: 1, y: max(0.9, 0.9 + 0.1 * visible), anchor: .top)
        }
    }
}
