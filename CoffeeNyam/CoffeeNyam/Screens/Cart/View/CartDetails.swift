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
        ScrollView {
            ForEach(Array(vm.items.keys), id: \.self) { key in
                if let count = vm.items[key] {
                    Text("\(key.name): \(count)")
                }
            }
            
            Button("Close") {
                close()
            }
        }
    }
}
