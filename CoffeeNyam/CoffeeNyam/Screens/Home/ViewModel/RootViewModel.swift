//
//  RootViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import Foundation

@MainActor
final class RootViewModel: ObservableObject {
    @Published var isAuthenticated: Bool

    private let appSessionStore: AppSessionStoreProtocol
    private let tokenViewModel: TokenViewModelProtocol
    private let coordinator: Coordinator
    private let cartViewModel: CartViewModel
    private let menuViewModel: MenuViewModel

    init(
        appSessionStore: AppSessionStoreProtocol,
        tokenViewModel: TokenViewModelProtocol,
        coordinator: Coordinator,
        cartViewModel: CartViewModel,
        menuViewModel: MenuViewModel,
    ) {
        self.appSessionStore = appSessionStore
        self.tokenViewModel = tokenViewModel
        self.coordinator = coordinator
        self.cartViewModel = cartViewModel
        self.menuViewModel = menuViewModel
        self.isAuthenticated = appSessionStore.isAuthenticated
    }

    func syncAuthenticationState() {
        isAuthenticated = appSessionStore.isAuthenticated
    }

    func logout() {
        isAuthenticated = false
        appSessionStore.isAuthenticated = false
        tokenViewModel.deliteToken()
        coordinator.presentedSheet = nil
        coordinator.popToRoot()
        cartViewModel.items = [:]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.005) { [weak self] in
            self?.menuViewModel.currentOrder = nil
        }
    }
}
