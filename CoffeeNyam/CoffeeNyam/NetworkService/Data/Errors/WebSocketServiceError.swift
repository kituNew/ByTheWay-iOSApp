//
//  WebSocketServiceError.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

enum WebSocketServiceError: Error {
    case invalidMessage
    case socketClosed
    case timeout
    case failedPayment
    case decodingError
}
