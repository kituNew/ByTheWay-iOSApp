//
//  ToppingCategory.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 22.10.2025.
//

import Foundation

struct ToppingCategory: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var isSingleSelect: Bool = false
}
