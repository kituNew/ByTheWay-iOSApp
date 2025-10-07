//
//  MenuCategory.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 07.10.2025.
//

enum MenuCategory: Identifiable, Hashable {
    case coffee
    case dessert
    case drink

    var id: Int {
        switch self {
        case .coffee:
            return 1
        case .dessert:
            return 2
        case .drink:
            return 3
        }
    }
    
    var name: String {
        switch self {
        case .coffee:
            return "Кофе"
        case .dessert:
            return "Десерты"
        case .drink:
            return "Напитки"
        }
    }
}
