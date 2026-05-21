//
//  AppContainer.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import SwiftUI

@MainActor
final class AppContainer {
    let localStorageManager: LocalStorageProtocol
    let tokenViewModel: TokenViewModel
    let networkService: NetworkServiceProtocol
    let webSocketService: WebSocketServiceProtocol
    let paymentWebSocketService: PaymentWebSocketServiceProtocol
    let imageService: ImageServiceProtocol
    let locationService: LocationService
    let appSessionStore: AppSessionStoreProtocol

    let coordinator: Coordinator

    let rootViewModel: RootViewModel
    let registrationViewModel: RegistrationViewModel
    let menuViewModel: MenuViewModel
    let cartViewModel: CartViewModel
    let profileViewModel: ProfileViewModel

    init() {
        let localStorageManager = LocalStorageManager()
        let tokenViewModel = TokenViewModel()
        let networkService = NetworkService(tokenViewModel: tokenViewModel)
        let webSocketService = WebSocketService()
        let paymentWebSocketService = PaymentWebSocketService(webSocketService: webSocketService)
        let imageService = ImageService(localStorageManager: localStorageManager)
        let locationService = LocationService()
        let coordinator = Coordinator()
        let appSessionStore = AppSessionStore()
        let registrationViewModel = RegistrationViewModel(
            networkService: networkService,
            tokenViewModel: tokenViewModel
        )
        let menuViewModel = MenuViewModel(networkService: networkService)
        let cartViewModel = CartViewModel(networkService: networkService, paymentService: paymentWebSocketService)
        let profileViewModel = ProfileViewModel(networkService: networkService)

        AppLaunchConfiguration.setMockTockenForUITests(tokenViewModel: tokenViewModel, appSessionStore: appSessionStore)

        let rootViewModel = RootViewModel(
            appSessionStore: appSessionStore,
            tokenViewModel: tokenViewModel,
            coordinator: coordinator,
            cartViewModel: cartViewModel,
            menuViewModel: menuViewModel
        )

        tokenViewModel.networkService = networkService

        self.localStorageManager = localStorageManager
        self.tokenViewModel = tokenViewModel
        self.networkService = networkService
        self.webSocketService = webSocketService
        self.paymentWebSocketService = paymentWebSocketService
        self.imageService = imageService
        self.locationService = locationService
        self.coordinator = coordinator
        self.appSessionStore = appSessionStore

        self.rootViewModel = rootViewModel
        self.registrationViewModel = registrationViewModel
        self.menuViewModel = menuViewModel
        self.cartViewModel = cartViewModel
        self.profileViewModel = profileViewModel
    }
}
