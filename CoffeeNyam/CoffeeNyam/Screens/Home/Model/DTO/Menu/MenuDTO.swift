//
//  MenuDTO.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 09.07.2025.
//

import Foundation

struct MenuDTO: Codable {
    let promos: [PromoDTO]
    let categories: [CategoryDTO]
    let items: [MenuItemDTO]
    
    enum CodingKeys: String, CodingKey {
        case promos = "Promos"
        case categories = "Categories"
        case items = "Items"
    }
}

struct PromoDTO: Codable, Identifiable {
    let id: String?
    let image: String
}

struct CategoryDTO: Codable, Identifiable {
    let id: String
    let name: String
    let toppings: [ToppingDTO]
}

struct ToppingDTO: Codable, Identifiable {
    let id: String
    let name: String
    let price: Int?
    let imageURL: String?
}

struct MenuItemDTO: Codable, Identifiable {
    let id: String
    let name: String
    let image: String
    let category: String
    let price: Double
    let cookTime: Int
    let availability: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case image
        case category
        case price
        case cookTime = "cooktime"
        case availability
    }
}
