//
//  CartDetails.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 15.10.2025.
//

import SwiftUI

struct CartDetails: View {
    @EnvironmentObject var vm: CartViewModel
    let close: () -> Void
    let toPay: () -> Void
    
    @State var toClose: () -> Void = {}
    
    var body: some View {
        ScrollView {
            Spacer()
                .frame(height: 20)
            
            ForEach(Array(vm.items.keys), id: \.self) { key in
                if let count = vm.items[key] {
                    CartItem(key: key, count: count, pricePerItem: vm.pricePerItem, itemCart: vm.updateCart, toClose: toClose)
                }
            }
        }
        .onAppear {
            toClose = {
                if vm.items.isEmpty {
                    close()
                }
            }
        }
        
        HStack {
            Button("Закрыть") {
                close()
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button("Оплатить") {
                toPay()
            }
            .padding(.horizontal, 32)
        }
    }
    
    private struct CartItem: View {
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
                    .padding(.horizontal)
                    
                    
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
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                                        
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
            .padding(.horizontal, 8)
            .frame(height: 70)
            .border(Color.gray.opacity(0.2), width: 1)
            .padding(.horizontal, 8)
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
}
