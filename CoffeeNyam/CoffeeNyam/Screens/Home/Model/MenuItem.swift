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
    let sizes: [MenuItemSize]?
    let imageURL: String = ""
    let baseImageURL: String = ""
    var available: Bool = true
    
    var toppings: [Topping] = []
    var size: MenuItemSize? = nil
    
    init(name: String, price: Double, category: MenuCategory, sizes: [MenuItemSize]? = nil, available: Bool = true, toppings: [Topping] = []) {
        self.name = name
        self.price = price
        self.category = category
        self.sizes = sizes
        self.available = available
        self.toppings = toppings
        if let firstSize = sizes?.first {
            self.size = firstSize
        }
    }
}
