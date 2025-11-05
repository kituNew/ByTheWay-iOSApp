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
    var placeholderColor: (Int, Int, Int) = (0, 0, 0)
    
    func hash(into hasher: inout Hasher) {
        id.hash(into: &hasher)
        name.hash(into: &hasher)
        price.hash(into: &hasher)
        imageURL?.hash(into: &hasher)
        placeholderImage?.hash(into: &hasher)
        placeholderColor.0.hash(into: &hasher)
        placeholderColor.1.hash(into: &hasher)
        placeholderColor.2.hash(into: &hasher)
    }
    
    static func == (lhs: Topping, rhs: Topping) -> Bool {
        lhs.id == rhs.id
    }
}
