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
    @State var isAuthenticated: Bool = false
    
    var body: some View {
        Group {
            if !isAuthenticated {
                RegistrationView(isAuthenticated: $isAuthenticated)
                    .environmentObject(coordinator)
                    .environmentObject(registrationViewModel)
            } else {
                MenuPagerViewVertical(vm: menuViewModel)
            }
        }
        .fullScreenCover(item: $coordinator.presentedSheet) { sheet in
            sheetView(for: sheet)
                .interactiveDismissDisabled(true)
        }
    }
    
    @ViewBuilder
    func sheetView(for sheet: ModalSheet) -> some View {
        switch sheet {
        case .none:
            EmptyView()
        }
    }
}
