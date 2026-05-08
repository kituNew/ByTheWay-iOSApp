//
//  Toppings.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 22.10.2025.
//

import Foundation

struct Topping: Identifiable, Hashable {
    var id: String
    let name: String
    let price: Double
    var imageURL: String? = nil
    var placeholderImage: String? = nil
    
    init(id: String, name: String, price: Double, imageURL: String? = nil, placeholderImage: String? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.imageURL = imageURL
        self.placeholderImage = placeholderImage
    }
    
    init(dto: ToppingDTO) {
        self.init(id: dto.id, name: dto.name, price: Double(dto.price ?? 0), imageURL: dto.imageURL)
    }
}
