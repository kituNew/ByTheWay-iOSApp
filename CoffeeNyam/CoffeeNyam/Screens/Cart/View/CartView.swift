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
            Button(action: { coordinator.presentedSheet = .cartDetails },
                   label:{
                        Image(systemName: "cart.circle.fill")
                            .resizable()
                            .frame(width: 50, height: 50)
                            .padding(.bottom, 32)
                            .padding(.trailing, 32)
            })
            .overlay(
                Text(String(vm.summCount))
                    .font(.system(size: 14, weight: .bold, design: .default))
                    .frame(width: 50, height: 20)
                    .background(.white)
                    .cornerRadius(8)
                    .padding(.bottom, 32)
                    .padding(.trailing, 32)
            ,
            alignment: .bottomTrailing)
        }
    }
}
