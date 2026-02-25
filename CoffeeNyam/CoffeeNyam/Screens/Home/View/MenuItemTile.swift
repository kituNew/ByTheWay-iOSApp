//
//  CollapsiblePromoImageCarousel.swift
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
    
    private let cardRadius: CGFloat = 20
    private let imageRadius: CGFloat = 18
    private let sizeOfImage : CGFloat = UIScreen.main.bounds.size.width * 0.38
    static var width: CGFloat { UIScreen.main.bounds.size.width * 0.38 + 24 }
    static var height: CGFloat { UIScreen.main.bounds.size.width * 0.38 + 24 + 48 }
    
    var body: some View {
        VStack(alignment: .leading) {
            TimeBadge(text: "25" + " мин")
            
            ZStack(alignment: .bottomTrailing) {
                TileImage(imageURL: URL(string: item.imageURL), cornerRadius: imageRadius)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(width: sizeOfImage, height: sizeOfImage*0.75)
                    .aspectRatio(1, contentMode: .fit)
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
            
            Group {
                if countItems(item) > 0 {
                    WideStepperBar(
                        count: countItems(item),
                        minus: { itemCart(item, -1) },
                        plus: { itemCart(item, 1) },
                        enabled: item.available,
                        accent: .brandGreen
                    )
                    .frame(height: 10)
                } else {
                    WideAddBar(
                        action: { addToCart(item) },
                        enabled: item.available,
                        accent: .brandGreen
                    )
                    .frame(height: 10)
                }
            }
            .padding(.vertical, 8)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        )
        .onTapGesture { if item.available { onAdd(item) } }
        .frame(maxWidth: .infinity)
    }

    private func price(_ minorUnits: Double) -> String {
        String(format: "%.0f₽", minorUnits)
    }
}


private struct TileImage: View {
    let imageURL: URL?
    let cornerRadius: CGFloat

    var body: some View {
        Group {
            if let url = imageURL {
                AsyncImage(url: url, transaction: .init(animation: .easeInOut)) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(Color.secondary.opacity(0.08))
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private var placeholder: some View {
        Image("FoodMock")
            .resizable()
            .font(.largeTitle)
            .foregroundStyle(.secondary.opacity(0.5))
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
