//
//  WebSocketServiceProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation

protocol WebSocketServiceProtocol {
    func connect(to url: URL)
    func disconnect()
    func send(text: String) async throws
    func send<DataDTO: Encodable>(_ dto: DataDTO) async throws
    func receive() async throws -> String
    func ping() async throws
}
