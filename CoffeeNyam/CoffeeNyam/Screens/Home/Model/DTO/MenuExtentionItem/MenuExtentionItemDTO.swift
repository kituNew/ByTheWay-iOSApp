//
//  MenuExtentionItemDTO.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 09.07.2025.
//

import Foundation

struct MenuExtentionItemDTO: Codable {
    let id: String
    let name: String
    let price: Double
    let category: String
    let imageURL: String
    let imagePlaseholder: String
    var available: Bool
    var cookingTime: Int
    var description: String?
    var weight: Int?
}

