//
//  MenuCategory.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 07.10.2025.
//

import Foundation

struct MenuCategory: Identifiable, Hashable {
    var id: String
    var name: String
    var toppings: [Topping] = []
    
    init(id: String, name: String, toppings: [Topping] = []) {
        self.id = id
        self.name = name
        self.toppings = toppings
    }
    
    init (dto: CategoryDTO) {
        self.init(id: dto.id, name: dto.name, toppings: dto.toppings.map { .init(dto: $0) })
    }
}
