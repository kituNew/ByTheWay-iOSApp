//
//  MenuItemTile.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 08.10.2025.
//

import SwiftUI

struct MenuItemTile: View {
    let item: MenuItem
    let onAdd: (MenuItem) -> Void
    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    @Binding var itemsCart: [MenuItem: Int]

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.08))
                Image(systemName: "cup.and.saucer.fill")
                    .font(.title2)
                    .opacity(0.4)
            }
            .frame(maxWidth: .infinity) // заполнить ширину ячейки
            .aspectRatio(1, contentMode: .fit) // квадратная «картинка» внутри тайла

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)

                Text(price(item.price))
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if !item.available {
                    Text("Нет в наличии")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 8)
            
            HStack {
                HStack(spacing: 8) {
                    if let i = itemsCart[item] {
                        Button {
                                itemCart(item, -1)
                            } label: {
                                Image(systemName: "minus.circle.fill").font(.title3) // чуть меньше
                            }
                            .buttonStyle(.plain)
                            .opacity(item.available ? 1 : 0.35)

                            Text("\(i)")
                                .font(.headline)
                                .monospacedDigit()
                                .frame(minWidth: 22, alignment: .center) // резерв места
                                .lineLimit(1)
                                .layoutPriority(1)                       // не сжимать первым

                            Button {
                                itemCart(item, 1)
                            } label: {
                                Image(systemName: "plus.circle.fill").font(.title3)
                            }
                            .buttonStyle(.plain)
                            .opacity(item.available ? 1 : 0.35)
                    } else {
                        Button {
                            addToCart(item)
                        } label: {
                            Image(systemName: "plus.circle.fill").font(.title3)
                        }
                        .buttonStyle(.plain)
                        .opacity(item.available ? 1 : 0.35)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
        )
        .onTapGesture {
            if (item.available) {
                onAdd(item)
            }
        }
    }

    private func price(_ minorUnits: Double) -> String {
        String(format: "%.0f ₽", minorUnits)
    }
}

