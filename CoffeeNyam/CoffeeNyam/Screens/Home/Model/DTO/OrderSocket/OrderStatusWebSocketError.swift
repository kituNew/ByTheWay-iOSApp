//
//  OrderStatusWebSocketError.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

enum OrderStatusWebSocketError: Error {
    case invalidMessage
    case invalidURL
    case decodingError
}
