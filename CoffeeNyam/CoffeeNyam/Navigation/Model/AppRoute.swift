//
//  AppRoute.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

enum AppRoute: Identifiable, Equatable {
    case profile
    case historyOfOrders
    
    var id: Int {
        switch self {
        case .profile:
            return 0
        case .historyOfOrders:
            return 1
        }
    }
}

