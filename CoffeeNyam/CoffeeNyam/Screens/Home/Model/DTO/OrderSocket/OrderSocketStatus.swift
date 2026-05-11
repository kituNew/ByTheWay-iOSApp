//
//  OrderSocketStatus.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

enum OrderSocketStatus: String, Decodable {
    case creating = "CREATING"
    case created = "CREATED"
    case cooking = "COOKING"
    case waiting = "WAITING"
    case done = "DONE"
    case cancel = "CANCEL"

    var isFinal: Bool {
        self == .done || self == .cancel
    }
}
