//
//  MenuItem.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import Foundation

struct MenuItem: Identifiable, Hashable {
    let id: UUID = UUID()
    let name: String
    let price: Double
    let category: MenuCategory
    let sizes: [MenuItemSize] = []
    let imageURL: String = ""
    let baseImageURL: String = ""
    var available: Bool = true
    
    var toppings: [Topping] = []
}
