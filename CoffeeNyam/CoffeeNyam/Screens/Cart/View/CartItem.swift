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
    
    var body: some View {
        HStack {
            placeholder
                .frame(width: 60, height: 60)
            
            VStack {
                HStack {
                    Text(key.name)
                    
                    if let size = key.size {
                        Text(size.name)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                
                HStack {
                    if key.toppings.isEmpty {
                        Text(" ")
                            .font(.system(size: 20))
                    }
                    ForEach(Array(key.toppings.enumerated()), id: \.offset) { index, topping in
                        if index < 3 {
                            if let image = topping.placeholderImage {
                                Image(systemName: image)
                                    .font(.system(size: 20, weight: .semibold))
                                    .opacity(0.95)
                                    .foregroundStyle(
                                        Color(
                                            red:   Double(topping.placeholderColor.0) / 255.0,
                                            green: Double(topping.placeholderColor.1) / 255.0,
                                            blue:  Double(topping.placeholderColor.2) / 255.0
                                        )
                                    )
                            } else {
                                Text("\(topping.name)")
                                    .padding(.horizontal, 8)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
                                    
            VStack {
                Text(String(Int(pricePerItem(key, count)))+"RUB")
                
                HStack(spacing: 8) {
                    Button(action: {
                        itemCart(key, -1)
                        toClose()
                    }) {
                        Image(systemName: "minus")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(Color(.systemGray6)))
                    }
                    .buttonStyle(.plain)

                    Text("\(count)")
                        .font(.headline.monospacedDigit())
                        .frame(minWidth: 22)

                    Button(action: { itemCart(key, 1) }) {
                        Image(systemName: "plus")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 18, height: 18)
                            .background(Circle().fill(Color(.systemGray6)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
                )
            }
            .frame(width: 80)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.10), radius: 18, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }
    
    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.secondary.opacity(0.08))
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 20))
                .foregroundStyle(.secondary.opacity(0.5))
        }
    }
}
