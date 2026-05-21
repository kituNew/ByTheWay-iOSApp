//
//  CartItem.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 19.01.2026.
//

import SwiftUI

struct CartItem: View {
    var key: MenuItem
    var count: Int
    var pricePerItem: (MenuItem, Int) -> Double
    let itemCart: (MenuItem, Int) -> Void
    var toClose: () -> Void

    private var toppingsText: String? {
        guard !key.toppings.isEmpty else { return nil }
        let names = key.toppings.map { $0.name }.joined(separator: ", ")
        return "Добавлено: \(names)"
    }

    private var titleText: String {
//        if let size = key.size {
//            return "\(key.name) \(size.name)"
//        }
        return key.name
    }

    private var priceText: String {
        "\(Int(pricePerItem(key, count))) ₽"
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            // ЛЕВАЯ КАРТИНКА
            CustomAsyncImage(urlString: key.imageURL/*, placeholder: key.imagePlaseholder*/)
                .frame(width: 70, height: 70)

            // ЦЕНТР: ТЕКСТЫ
            VStack(alignment: .leading, spacing: 6) {
                Text(titleText)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.brandGreen)
                    .lineLimit(1)
                    .truncationMode(.tail)

                if let toppingsText {
                    Text(toppingsText)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.black.opacity(0.35))
                        .lineLimit(1)
                        .truncationMode(.tail)
                } else {
                    // чтобы верстка не "прыгала"
                    Text(" ")
                        .font(.system(size: 14))
                }

                Text(priceText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.black.opacity(0.75))
            }

            Spacer(minLength: 8)

            // ПРАВО: СТЕППЕР
            CustomStepper(leftButton: {
                itemCart(key, -1)
                toClose()
            }, count: count, rightButton: {
                itemCart(key, 1)
            })
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("cartDetails.item.\(key.id)")
        // если хочешь разделитель снизу как в списке:
//        .overlay(alignment: .bottom) {
//            Rectangle()
//                .fill(Color.black.opacity(0.06))
//                .frame(height: 1)
//        }
    }
}
