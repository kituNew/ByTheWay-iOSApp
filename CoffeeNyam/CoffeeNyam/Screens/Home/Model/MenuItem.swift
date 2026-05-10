//
//  MenuItem.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import Foundation

struct MenuItem: Identifiable, Hashable {
    let id: String
    let name: String
    let price: Double
    let category: MenuCategory
    let imageURL: String
    let imagePlaseholder: String
    var available: Bool
    var cookingTime: Int
    var description: String?
    var weight: Int?
    
    var toppings: [Topping] = []
    
    init(
        id: String,
        name: String,
        price: Double,
        category: MenuCategory,
        imageURL: String = "",
        available: Bool = true,
        toppings: [Topping] = [],
        cookingTime: Int = 25,
        imagePlaseholder: String = "FoodMock",
        description: String? = nil,
        weight: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.price = price
        self.category = category
        self.imageURL = imageURL
        self.available = available
        self.toppings = toppings
        self.cookingTime = cookingTime
        self.imagePlaseholder = imagePlaseholder
        self.description = description
        self.weight = weight
    }
    
    static func == (lhs: MenuItem, rhs: MenuItem) -> Bool {
        lhs.id == rhs.id && lhs.toppings == rhs.toppings
    }
    
    init(dto: MenuExtentionItemDTO, category: MenuCategory) {
        self.id = dto.id
        self.name = dto.name
        self.price = dto.price
        self.category = category
        self.imageURL = dto.image
        self.available = dto.availability
        self.cookingTime = dto.cooktime
        self.imagePlaseholder = dto.imagePlaseholder ?? ""
        self.description = dto.description
        self.weight = dto.weight
    }
}
