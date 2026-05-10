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
    let category_id: String
    let category_name: String
    let image: String
    let imagePlaseholder: String?
    var availability: Bool
    var cooktime: Int
    var description: String?
    var weight: Int?
}

