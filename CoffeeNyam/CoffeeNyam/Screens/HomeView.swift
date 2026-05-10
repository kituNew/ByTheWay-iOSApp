//
//  HomeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 18.09.2025.
//

import SwiftUI

struct HomeView: View {
    let localStorageManager: LocalStorageProtocol
    let tokenViewModel: TokenViewModel
    let networkService: NetworkServiceProtocol
    let imageService: ImageServiceProtocol
    let locationService: LocationService
    let appSessionStore: AppSessionStoreProtocol

    @StateObject private var coordinator: Coordinator
    @StateObject private var registrationViewModel: RegistrationViewModel
    @StateObject private var menuViewModel: MenuViewModel
    @StateObject private var cartViewModel: CartViewModel
    @StateObject private var profileViewModel: ProfileViewModel

    @State private var isAuthenticated = false

    init(
        localStorageManager: LocalStorageProtocol,
        tokenViewModel: TokenViewModel,
        networkService: NetworkServiceProtocol,
        imageService: ImageServiceProtocol,
        locationService: LocationService,
        appSessionStore: AppSessionStoreProtocol,
        coordinator: Coordinator,
        registrationViewModel: RegistrationViewModel,
        menuViewModel: MenuViewModel,
        cartViewModel: CartViewModel,
        profileViewModel: ProfileViewModel
    ) {
        self.localStorageManager = localStorageManager
        self.tokenViewModel = tokenViewModel
        self.networkService = networkService
        self.imageService = imageService
        self.locationService = locationService
        self.appSessionStore = appSessionStore

        _coordinator = StateObject(wrappedValue: coordinator)
        _registrationViewModel = StateObject(wrappedValue: registrationViewModel)
        _menuViewModel = StateObject(wrappedValue: menuViewModel)
        _cartViewModel = StateObject(wrappedValue: cartViewModel)
        _profileViewModel = StateObject(wrappedValue: profileViewModel)
    }
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            Group {
                if !isAuthenticated {
                    RegistrationView(isAuthenticated: $isAuthenticated)
                        .environmentObject(coordinator)
                        .environmentObject(registrationViewModel)
                } else {
                    VStack {
                        FixedPartOfHomeView(isDisactiveMenu: menuViewModel.isDisableProfileButton)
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
            .navigationDestination(for: AppRoute.self) { route in
                nextView(for: route)
            }
         }
        .sheet(item: $coordinator.presentedSheet) { sheet in
            sheetView(for: sheet)
        }
        .onAppear {            
            profileViewModel.logout = {
                DispatchQueue.main.async {
                    isAuthenticated = false
                    appSessionStore.isAuthenticated = false
                    tokenViewModel.deliteToken()
                    coordinator.presentedSheet = nil
                    coordinator.popToRoot()
                    cartViewModel.items = [:]
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.005) {
                        menuViewModel.currentOrder = nil
                    }
                }
            }
            
            locationService.requestCurrentLocation { location in
//                cartViewModel.loadAddress(userLocation: location)
                cartViewModel.loadMockAddress(userLocation: location, falture: profileViewModel.logout)
            }
            
            isAuthenticated = appSessionStore.isAuthenticated
            
            
            tokenViewModel.setToken("any.eyJ1c2VyX2lkIjoiNTUwZTg0MDAtZTI5Yi00MWQ0LWE3MTYtNDQ2NjU1NDQwMDAwIn0.any")
            
//            MARK: Включить с бэком
//            TokenViewModel.shared.refreshToken(falture: profileViewModel.logout)
            menuViewModel.loadMenu()
//            menuViewModel.load()
        }
    }
    
    @ViewBuilder
    func sheetView(for sheet: ModalSheet) -> some View {
        switch sheet {
        case .menuTileDetails(let item):
            MenuTileDetails(item: item,
                               close: { coordinator.presentedSheet = nil },
                               addToCart: { cartViewModel.add($0)},
                               possibleToppings: menuViewModel.categoryToToppings[item.category.id]?.toppings ?? [],
                               toUpdate: menuViewModel.getRealExtendentItem
            )
        case .cartDetails:
            CartDetails(close: { coordinator.presentedSheet = nil },
                        toPay: { coordinator.presentedSheet = .cartGetPay },
                        toppings: { menuViewModel.categoryToToppings[$0.category.id]?.toppings ?? []},
                        setOrder: menuViewModel.setOrder,
                        toUpdate: menuViewModel.getRealExtendentItem,
                        user: $profileViewModel.user,
                        loadUser: profileViewModel.loadMockUser // loadUser
            )
                .environmentObject(cartViewModel)
        case .cartGetPay:
            CartGetPayView(close: { coordinator.presentedSheet = nil })
                .environmentObject(cartViewModel)
        case .registrationCode(let phoneNumber):
            RegistrationCodeView(appSessionStore: appSessionStore, phoneNumber: phoneNumber, isAuthenticated: $isAuthenticated)
                .environmentObject(coordinator)
                .environmentObject(registrationViewModel)
        }
    }
    
    @ViewBuilder
    func nextView(for route: AppRoute) -> some View {
        switch route {
        case .profile:
            ProfileView(viewModel: profileViewModel)
                .environmentObject(coordinator)
        case .historyOfOrders:
            HistoryOfOrdersView(viewModel: profileViewModel)
                .environmentObject(coordinator)
        }
    }
}
