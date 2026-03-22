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
    let imagePlaseholder: String
    var available: Bool
    var cookingTime: Int
    let description: String
    let weight: Int
    
    var toppings: [Topping] = []
    var size: MenuItemSize? = nil
    
    init(name: String,
         price: Double,
         category: MenuCategory,
         sizes: [MenuItemSize]? = nil,
         available: Bool = true,
         toppings: [Topping] = [],
         cookingTime: Int = 25,
         imagePlaseholder: String = "FoodMock",
         description: String = "Вкусно до анального свиста",
//         description: String = "Вкусно до анального свиста, вапро вапрол вапро вапрол вапрол вапрол втапрол вапрол вапрол вапрол вапрол авпро, сампрол апрол апролд вапролд авпролд вапрол, вапро вапрол вапро вапрол вапрол вапрол втапрол вапрол вапрол вапрол вапрол авпро, сампрол апрол апролд вапролд авпролд вапрол, вапро вапрол вапро вапрол вапрол вапрол втапрол вапрол вапрол вапрол вапрол авпро, сампрол апрол апролд вапролд авпролд вапрол",
         weight: Int = 300
    ) {
        self.name = name
        self.price = price
        self.category = category
        self.sizes = sizes
        self.available = available
        self.toppings = toppings
        if let firstSize = sizes?.first {
            self.size = firstSize
        }
        self.cookingTime = cookingTime
        self.imagePlaseholder = imagePlaseholder
        self.description = description
        self.weight = weight
    }
}
