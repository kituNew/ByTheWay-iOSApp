//
//  CartGetPayView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 05.11.2025.
//

import SwiftUI

struct CartGetPayView: View {
    @EnvironmentObject var vm: CartViewModel
    let close: () -> Void
    
    public var body: some View {
        Text("Оплата успешно прошла!")
            .onAppear {
                vm.items.removeAll()
            }
    }
}
