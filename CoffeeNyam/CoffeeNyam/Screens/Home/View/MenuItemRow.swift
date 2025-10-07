//
//  MenuItemRow.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI

struct MenuItemRow: View {
    let item: MenuItem
    let onAdd: (MenuItem) -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Заглушка картинки
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.08))
                    .frame(width: 88, height: 88)
                Image(systemName: "cup.and.saucer.fill")
                    .font(.title2)
                    .opacity(0.4)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.headline)
                    .lineLimit(2)

                Text(price(Int(item.price)))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if !item.available {
                    Text("Нет в наличии")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            Button {
                onAdd(item)
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .opacity(item.available ? 1 : 0.35)
            .disabled(!item.available)
        }
        .padding(12)
        // облегчённый фон карточки:
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }

    private func price(_ minorUnits: Int) -> String {
        let rub = Double(minorUnits)
        return String(format: "%.0f ₽", rub)
    }
}
