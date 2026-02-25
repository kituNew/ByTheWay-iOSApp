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
                NavigationStack(path: $coordinator.startPath) {
                    FixedPartOfHomeView()
                        .environmentObject(coordinator)
                    
                    CoffeeshopPagerViewVertical(vm: menuViewModel, addToCart: { cartViewModel.add($0) },
                                                itemCart: { item, q in cartViewModel.updateCart(item, q) }, countItems: cartViewModel.countItems)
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
        }
    }
    
    @ViewBuilder
    func sheetView(for sheet: ModalSheet) -> some View {
        switch sheet {
        case .menuTileDetails(let item):
            MenuTileDetails(item: item, close: { coordinator.presentedSheet = nil }, addToCart: { cartViewModel.add($0)}, toppings: menuViewModel.categoryToToppings[item.category] ?? [:])
        case .cartDetails:
            CartDetails(close: { coordinator.presentedSheet = nil }, toPay: { coordinator.presentedSheet = .cartGetPay }, toppings: { menuViewModel.categoryToToppings[$0.category] ?? [:]} )
                .environmentObject(cartViewModel)
        case .cartGetPay:
            CartGetPayView(close: { coordinator.presentedSheet = nil })
                .environmentObject(cartViewModel)
        case .profile:
            ProfileView(viewModel: menuViewModel)
                .environmentObject(coordinator)
        case .favorites:
            FavoritesView(viewModel: menuViewModel, addToCart: { cartViewModel.add($0) },
                          itemCart: { item, q in cartViewModel.updateCart(item, q) }, countItems: cartViewModel.countItems)
                .environmentObject(coordinator)
        case .registrationCode(let phoneNumber):
            RegistrationCodeView(phoneNumber: phoneNumber, isAuthenticated: $isAuthenticated)
                .environmentObject(coordinator)
                .environmentObject(registrationViewModel)
        }
    }
}
