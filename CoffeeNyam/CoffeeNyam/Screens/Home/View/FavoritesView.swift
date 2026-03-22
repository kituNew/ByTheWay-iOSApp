//
//  FavoritesView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 26.11.2025.
//

import SwiftUI

//struct FavoritesView: View {
//    @StateObject var viewModel: MenuViewModel
//    @EnvironmentObject var coordinator: Coordinator
//    
//    let addToCart: (MenuItem) -> Void
//    let itemCart: (MenuItem, Int) -> Void
//    let countItems: (MenuItem) -> Int
//    
//    var favoriteItems: [MenuItem] {
//        viewModel.items.filter { $0.isFavorite }
//    }
//    
//    var body: some View {
//        Group {
//            if favoriteItems.isEmpty {
//                Text("Вы пока не добавили ни одного товара в избранное.")
//            } else {
//                baseView
//            }
//        }
//    }
//    
//    private var baseView: some View {
//        VStack {
//            Spacer()
//                .frame(height: 24)
//            
//            ScrollView {
//                grid(for: favoriteItems)
//            }
//        }
//    }
//    
//    private func grid(for items: [MenuItem]) -> some View {
//        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
//        return LazyVGrid(columns: columns, spacing: 12) {
//            ForEach(items, id: \.id) { item in
//                MenuItemTile(
//                    item: item,
//                    onAdd: { it in coordinator.presentedSheet = .menuTileDetails(tile: it) },
//                    addToCart: addToCart,
//                    itemCart: itemCart,
//                    countItems: countItems
//                )
//                .aspectRatio(1, contentMode: .fit)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.bottom, 24)
//    }
//}
