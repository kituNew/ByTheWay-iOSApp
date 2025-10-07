//
//  MenuCategoryPage.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI

struct MenuCategoryPage: View {
    let items: [MenuItem]
    let onAdd: (MenuItem) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12, pinnedViews: []) {
                ForEach(items, id: \.id) { item in
                    MenuItemRow(item: item, onAdd: onAdd)
                        .padding(.horizontal)
                }

                Spacer(minLength: 32)
            }
            .padding(.top, 12)
        }
    }
}
