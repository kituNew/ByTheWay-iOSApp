//
//  MenuItemTile.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 04.02.2026.
//

import SwiftUI

struct MenuItemTile: View {
    let item: MenuItem
    let onAdd: (MenuItem) -> Void
    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    let countItems: (MenuItem) -> Int
    private let imageWidth: CGFloat?
    
    private let cardRadius: CGFloat = 20
    private let imageRadius: CGFloat = 18
    private let actionBarHeight: CGFloat = 30
    private var sizeOfImage: CGFloat {
        imageWidth ?? UIScreen.main.bounds.size.width * 0.38
    }
    static var width: CGFloat { UIScreen.main.bounds.size.width * 0.38 + 24 }
    static var height: CGFloat { UIScreen.main.bounds.size.width * 0.38 + 24 + 48 }

    init(
        item: MenuItem,
        onAdd: @escaping (MenuItem) -> Void,
        addToCart: @escaping (MenuItem) -> Void,
        itemCart: @escaping (MenuItem, Int) -> Void,
        countItems: @escaping (MenuItem) -> Int,
        imageWidth: CGFloat? = nil
    ) {
        self.item = item
        self.onAdd = onAdd
        self.addToCart = addToCart
        self.itemCart = itemCart
        self.countItems = countItems
        self.imageWidth = imageWidth
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            TimeBadge(text: String(item.cookingTime) + " мин")
            
            ZStack(alignment: .bottomTrailing) {
                CustomAsyncImage(urlString: item.imageURL/*, placeholder: item.imagePlaseholder*/)
                    .padding(10)
                    .clipShape(RoundedRectangle(cornerRadius: imageRadius))
                    .contentShape(RoundedRectangle(cornerRadius: imageRadius))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(width: sizeOfImage, height: sizeOfImage*0.75)
            }
            .overlay(alignment: .topTrailing) {
                if !item.available {
                    Text("Нет в наличии")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.orange, in: Capsule())
                        .foregroundStyle(.white)
                        .padding(8)
                }
            }
            
            Text(price(item.price))
                .font(.subheadline.weight(.semibold))
            
            Text(item.name)
                .font(.callout)
                .foregroundStyle(.primary)
                .frame(width: sizeOfImage, alignment: .leading)
            
            StableCartActionBar(
                count: countItems(item),
                add: { addToCart(item) },
                minus: { itemCart(item, -1) },
                plus: { itemCart(item, 1) },
                enabled: item.available,
                accent: .brandGreen,
                itemID: item.id
            )
            .frame(height: actionBarHeight, alignment: .center)
            .transaction { $0.animation = nil }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: cardRadius)
                .fill(Color(.white))
                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        )
        .onTapGesture { if item.available { onAdd(item) } }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("menuItem.tile.\(item.id)")
    }

    private func price(_ minorUnits: Double) -> String {
        String(format: "%.0f₽", minorUnits)
    }
}

private struct TimeBadge: View {
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "clock")
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .font(.system(size: 15, weight: .semibold))
        }
        .foregroundStyle(.secondary.opacity(0.55))
        .accessibilityLabel("Время приготовления \(text)")
    }
}

private struct StableCartActionBar: View {
    let count: Int
    let add: () -> Void
    let minus: () -> Void
    let plus: () -> Void
    var enabled: Bool
    let accent: Color
    let itemID: String

    private var isInCart: Bool { count > 0 }

    var body: some View {
        ZStack(alignment: .center) {
            WideAddBar(
                action: add,
                enabled: enabled,
                accent: accent
            )
            .opacity(isInCart ? 0 : 1)
            .allowsHitTesting(!isInCart)
            .accessibilityHidden(isInCart)
            .accessibilityIdentifier("menuItem.addButton.\(itemID)")

            WideStepperBar(
                count: count,
                minus: minus,
                plus: plus,
                enabled: enabled,
                accent: accent
            )
            .opacity(isInCart ? 1 : 0)
            .allowsHitTesting(isInCart)
            .accessibilityHidden(!isInCart)
            .accessibilityIdentifier("menuItem.stepper.\(itemID)")
        }
        .frame(maxWidth: .infinity)
        .frame(height: 30, alignment: .center)
    }
}

private struct WideAddBar: View {
    let action: () -> Void
    var enabled: Bool
    let accent: Color

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(accent)
                )
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.35)
        .disabled(!enabled)
        .accessibilityLabel("Добавить в корзину")
    }
}

private struct WideStepperBar: View {
    let count: Int
    let minus: () -> Void
    let plus: () -> Void
    var enabled: Bool
    let accent: Color

    var body: some View {
        HStack(spacing: 18) {
            Button(action: minus) {
                ZStack {
                    Circle()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.brandGreen)
                    
                    Image(systemName: "minus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 18, height: 18)
                }
            }
            .buttonStyle(.plain)
            .padding(.leading, 4)

            Text("\(count)")
                .font(.system(size: 18, weight: .bold).monospacedDigit())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)

            Button(action: plus) {
                ZStack {
                    Circle()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.brandGreen)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 18, height: 18)
                }
            }
            .buttonStyle(.plain)
            .padding(.trailing, 4)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 30)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(accent)
        )
        .opacity(enabled ? 1 : 0.35)
        .disabled(!enabled)
        .accessibilityLabel("Количество в корзине \(count)")
    }
}
