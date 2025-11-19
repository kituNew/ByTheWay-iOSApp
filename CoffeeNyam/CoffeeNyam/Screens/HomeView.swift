//
//  HomeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 18.09.2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject var coordinator = Coordinator()
    @StateObject var registrationViewModel = RegistrationViewModel()
    @StateObject var menuViewModel = MenuViewModel()
    @StateObject var cartViewModel = CartViewModel()
    @State var isAuthenticated: Bool = true
    
    var body: some View {
        Group {
            if !isAuthenticated {
                RegistrationView(isAuthenticated: $isAuthenticated)
                    .environmentObject(coordinator)
                    .environmentObject(registrationViewModel)
            } else {
                VStack(spacing: 4) {
                    Text("По-Пути")
                        .font(.system(size: 40, weight: .bold))
                    
                    CoffeeshopPagerViewVertical(vm: menuViewModel, addToCart: { cartViewModel.add($0) },
                                                itemCart: { item, q in cartViewModel.updateCart(item, q) }, itemsCart: $cartViewModel.items)
                        .environmentObject(coordinator)
                        .overlay(
                            CartView()
                                .environmentObject(cartViewModel)
                                .environmentObject(coordinator)
                            ,
                            alignment: .bottomTrailing
                        )
                }
            }
        }
        .sheet(item: $coordinator.presentedSheet) { sheet in
            sheetView(for: sheet)
                //.interactiveDismissDisabled(true)
        }
    }
    
    @ViewBuilder
    func sheetView(for sheet: ModalSheet) -> some View {
        switch sheet {
        case .menuTileDetails(let item):
            MenuTileDetails(item: item, close: { coordinator.presentedSheet = nil }, addToCart: { cartViewModel.add($0)}, toppings: menuViewModel.categoryToToppings[item.category] ?? [:])
        case .cartDetails:
            CartDetails(close: { coordinator.presentedSheet = nil }, toPay: { coordinator.presentedSheet = .cartGetPay })
                .environmentObject(cartViewModel)
        case .cartGetPay:
            CartGetPayView(close: { coordinator.presentedSheet = nil })
                .environmentObject(cartViewModel)
        }
    }
}
