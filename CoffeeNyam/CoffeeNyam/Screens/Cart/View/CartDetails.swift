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
    
    var body: some View {
        List {
            ForEach(Array(vm.items.keys), id: \.self) { key in
                if let count = vm.items[key] {
                    HStack {
                        Text("\(key.name): \(count)")
                        
                        Spacer()
                        
                        HStack {
                            ForEach(Array(key.toppings.enumerated()), id: \.offset) { index, topping in
                                if index < 3 {
                                    Text("\(topping.name)")
                                        .padding(.horizontal, 8)
                                }
                            }
                        }
                    }
                }
            }
            
            Button("Close") {
                close()
            }
        }
    }
}
