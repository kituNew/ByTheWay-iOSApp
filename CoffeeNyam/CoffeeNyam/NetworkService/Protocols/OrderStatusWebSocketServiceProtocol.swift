//
//  OrderStatusWebSocketServiceProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

protocol OrderStatusWebSocketServiceProtocol {
    func startTracking(
        orderId: String,
        onStatusChange: @escaping (OrderSocketStatus) -> Void,
        onFailure: @escaping (Error) -> Void
    )
    
    func stopTracking()
}
