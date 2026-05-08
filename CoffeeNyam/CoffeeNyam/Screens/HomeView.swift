//
//  HomeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 18.09.2025.
//

import SwiftUI

struct HomeView: View {
    private let networkService: NetworkService

    @StateObject private var coordinator: Coordinator
    @StateObject private var registrationViewModel: RegistrationViewModel
    @StateObject private var menuViewModel: MenuViewModel
    @StateObject private var cartViewModel: CartViewModel
    private var locationService: LocationService

    @State private var isAuthenticated: Bool

    init(networkService: NetworkService = NetworkService()) {
        self.networkService = networkService
        _isAuthenticated = State(initialValue: true) // мяу

        _coordinator = StateObject(wrappedValue: Coordinator())
        _registrationViewModel = StateObject(
            wrappedValue: RegistrationViewModel(networkService: networkService)
        )
        _menuViewModel = StateObject(wrappedValue: MenuViewModel())
        _cartViewModel = StateObject(wrappedValue: CartViewModel())
        
        CustomAsyncImage.loadImage = networkService.downloadImage
        TokenViewModel.shared.networkService = networkService
        
        locationService = LocationService()
    }
    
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
        .sheet(item: coordinator.regularSheetBinding) { sheet in
            sheetView(for: sheet)
        }
        .fullScreenCover(item: coordinator.fullScreenBinding) { sheet in
            sheetView(for: sheet)
        }
        .onAppear {
            cartViewModel.setAddress = coordinator.setAddress
            cartViewModel.getAddress = coordinator.getAddress
            cartViewModel.addOrder = coordinator.addOrder
            
            coordinator.logout = {
                isAuthenticated = false
                TokenViewModel.shared.setToken(nil)
                coordinator.presentedSheet = nil
                coordinator.deliteUser()
            }
            
            locationService.requestCurrentLocation { location in
                guard let location else {
//                    print("Локацию получить не удалось")
                    return
                }

//                print(location.coordinate.latitude)
//                print(location.coordinate.longitude)
                
                Address.calcuateNearest(to: location)
//                print("Ближайшее кафе: \(Address.nearestAddress?.rawValue ?? "Не удалось найти")")
            }
        }
    }
    
    @ViewBuilder
    func sheetView(for sheet: ModalSheet) -> some View {
        switch sheet {
        case .menuTileDetails(let item):
//            MenuTileDetails(item: item, close: { coordinator.presentedSheet = nil }, addToCart: { cartViewModel.add($0)}, toppings: menuViewModel.categoryToToppings[item.category] ?? [:])
            MenuTileDetailsNew(item: item, close: { coordinator.presentedSheet = nil }, addToCart: { cartViewModel.add($0)}, possibleToppings: menuViewModel.categoryToToppings[item.category] ?? [])
//            Text(item.name)
        case .cartDetails:
            CartDetails(close: { coordinator.presentedSheet = nil }, toPay: { coordinator.presentedSheet = .cartGetPay }, toppings: { menuViewModel.categoryToToppings[$0.category] ?? []}, setOrder: menuViewModel.setOrder)
                .environmentObject(cartViewModel)
        case .cartGetPay:
            CartGetPayView(close: { coordinator.presentedSheet = nil })
                .environmentObject(cartViewModel)
        case .profile:
            ProfileView(viewModel: menuViewModel)
                .environmentObject(coordinator)
        case .favorites:
            EmptyView()
//            FavoritesView(viewModel: menuViewModel, addToCart: { cartViewModel.add($0) },
//                          itemCart: { item, q in cartViewModel.updateCart(item, q) }, countItems: cartViewModel.countItems)
//                .environmentObject(coordinator)
        case .registrationCode(let phoneNumber):
            RegistrationCodeView(phoneNumber: phoneNumber, isAuthenticated: $isAuthenticated)
                .environmentObject(coordinator)
                .environmentObject(registrationViewModel)
        }
    }
}
