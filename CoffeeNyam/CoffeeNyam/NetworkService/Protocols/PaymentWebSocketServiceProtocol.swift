//
//  PaymentWebSocketServiceProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation

protocol PaymentWebSocketServiceProtocol {
    func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    )
}
