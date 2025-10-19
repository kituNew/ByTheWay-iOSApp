//
//  MenuItemSize.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 19.10.2025.
//

import Foundation

struct MenuItemSize: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var volume: Int
    var extraPrice: Double
}
