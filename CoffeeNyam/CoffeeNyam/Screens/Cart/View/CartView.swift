//
//  CartView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var vm: CartViewModel
    @EnvironmentObject var coordinator: Coordinator
    
    var body: some View {
        if vm.items.isEmpty {
            EmptyView()
        } else {
            ZStack {
                Text(String(vm.items.count))
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .foregroundColor(.red)
                    
                
                Button(action: { coordinator.presentedSheet = .cartDetails },
                       label:{
                            Image(systemName: "cart.circle.fill")
                                .resizable()
                                .frame(width: 50, height: 50)
                                .padding(32)
                })
            }
        }
    }
}
