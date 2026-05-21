//
//  CoffeeNyamApp.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 18.09.2025.
//

import SwiftUI

@main
struct CoffeeNyamApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            HomeView(
                localStorageManager: container.localStorageManager,
                tokenViewModel: container.tokenViewModel,
                networkService: container.networkService,
                imageService: container.imageService,
                locationService: container.locationService,
                appSessionStore: container.appSessionStore,
                coordinator: container.coordinator,
                rootViewModel: container.rootViewModel,
                registrationViewModel: container.registrationViewModel,
                menuViewModel: container.menuViewModel,
                cartViewModel: container.cartViewModel,
                profileViewModel: container.profileViewModel
                
            )
            .environment(\.imageLoader, container.imageService.downloadImage)
            .preferredColorScheme(.light)
        }
    }
}
