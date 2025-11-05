//
//  MenuItemTile.swift
//  CoffeeNyam
//

import SwiftUI

struct MenuItemTile: View {
    let item: MenuItem
    let onAdd: (MenuItem) -> Void
    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    @Binding var itemsCart: OrderedMap<MenuItem, Int>

    private let cardRadius: CGFloat = 20
    private let imageRadius: CGFloat = 18
    
    private var countItems: Int {
        let items = itemsCart.filter { $0.key.name == item.name }
        var x: Int = 0
        for (_, value) in items {
            x += value
        }
        return x
    }

    var body: some View {
        VStack(alignment: .leading) {
            ZStack(alignment: .bottomTrailing) {
                TileImage(imageURL: URL(string: item.imageURL), cornerRadius: imageRadius)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(width: UIScreen.main.bounds.size.width * 0.4, height: UIScreen.main.bounds.size.width * 0.4)
                    .aspectRatio(1, contentMode: .fit)

                
                if countItems > 0 {
                    StepperCapsule(
                        count: countItems,
                        minus: { itemCart(item, -1) },
                        plus: { itemCart(item, 1) },
                        enabled: item.available
                    )
                    .padding(10)
                } else {
                    AddCircleButton(action: { addToCart(item) }, enabled: item.available)
                        .padding(10)
                }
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
                .font(.title3.weight(.semibold))
            
            Text(item.name)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .frame(width: UIScreen.main.bounds.size.width * 0.4, alignment: .leading)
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
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.secondary.opacity(0.08))
            Image(systemName: "cup.and.saucer.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary.opacity(0.5))
        }
    }
}

private struct AddCircleButton: View {
    let action: () -> Void
    var enabled: Bool = true

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.headline.weight(.bold))
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
                )
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1 : 0.35)
        .disabled(!enabled)
        .accessibilityLabel("Добавить в корзину")
    }
}

private struct StepperCapsule: View {
    let count: Int
    let minus: () -> Void
    let plus: () -> Void
    var enabled: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            Button(action: minus) {
                Image(systemName: "minus")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(Color(.systemGray6)))
            }
            .buttonStyle(.plain)

            Text("\(count)")
                .font(.headline.monospacedDigit())
                .frame(minWidth: 22)

            Button(action: plus) {
                Image(systemName: "plus")
                    .font(.subheadline.weight(.bold))
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(Color(.systemGray6)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.white)
                .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        )
        .opacity(enabled ? 1 : 0.35)
        .disabled(!enabled)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Количество в корзине")
    }
}
