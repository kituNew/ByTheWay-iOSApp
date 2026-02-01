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
    let toppings: (MenuItem) -> OrderedMap<ToppingCategory, [Topping]>
    
    @State var toClose: () -> Void = {}
    
    @State var changeItem: ((MenuItem) -> Void)? = nil
    @State var currentItem: MenuItem? = nil
    
    var body: some View {
        if let currentItem_ = currentItem {
            MenuTileDetails(item: currentItem_, close: { withAnimation {
                currentItem = nil
                changeItem = nil
            } }, addToCart: changeItem ?? { _ in }, toppings: toppings(currentItem_))
        } else {
            cart
        }
    }
    
    private var cart: some View {
        VStack {
            ScrollView {
                Spacer()
                    .frame(height: 20)
                
                ForEach(Array(vm.items), id: \.key) { pair in
                    let key = pair.key
                    let count = pair.value

                    CartItem(
                        key: key,
                        count: count,
                        pricePerItem: vm.pricePerItem,
                        itemCart: vm.updateCart,
                        toClose: toClose
                    )
                    .onTapGesture {
                        withAnimation {
                            currentItem = key
                            changeItem = { vm.items.replace(key: key, with: ($0, count)) }
                        }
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
    }
}
