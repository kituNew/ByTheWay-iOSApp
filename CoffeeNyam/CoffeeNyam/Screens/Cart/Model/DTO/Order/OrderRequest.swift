//
//  OrderRequest.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct OrderRequest: RequestDTO {
    let positions: [PositionInCart]
    let type: String
    let address: String
    let cutlery: Int
    let comment: String?
    let timeToGetOrder: String
    
    init(positions: [PositionInCart], type: String, address: String, cutlery: Int, comment: String?, timeToGetOrder: String) {
        self.positions = positions
        self.type = type
        self.address = address
        self.cutlery = cutlery
        self.comment = comment
        self.timeToGetOrder = timeToGetOrder
    }
    
    init (order: Order) {
        self.positions = order.cart.map { (k, v) in
            PositionInCart(item_id: k.id, quantity: String(v), toppings: k.toppings.map { $0.id })
        }
        self.type = order.deliveryAdress == nil ? "pickup" : "delivery"
        self.address = order.deliveryAdress ?? order.address.address
        self.cutlery = order.cutlery
        self.comment = order.comment
        self.timeToGetOrder = order.timeToGetOrder.description
    }
}

struct PositionInCart: RequestDTO {
    let item_id: String
    let quantity: String
    let toppings: [String]
}
