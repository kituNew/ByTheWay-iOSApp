//
//  Toppings.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 22.10.2025.
//

import Foundation

struct Topping: Identifiable, Hashable {
    var id: UUID = UUID()
    let name: String
    let price: Double
    var imageURL: String? = nil
    var placeholderImage: String? = nil
}
