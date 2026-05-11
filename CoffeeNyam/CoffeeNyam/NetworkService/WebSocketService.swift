//
//  WebSocketService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation


final class WebSocketService: WebSocketServiceProtocol {
    private var task: URLSessionWebSocketTask?
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func connect(to url: URL) {
        disconnect()
        
        let task = session.webSocketTask(with: url)
        self.task = task
        task.resume()
    }
    
    func disconnect() {
        task?.cancel(with: .normalClosure, reason: nil)
        task = nil
    }
    
    func send(text: String) async throws {
        guard let task else {
            throw WebSocketServiceError.socketClosed
        }
        
        try await task.send(.string(text))
    }
    
    func send<DataDTO: Encodable>(_ dto: DataDTO) async throws {
        let data = try JSONEncoder().encode(dto)
        let text = String(data: data, encoding: .utf8) ?? ""
        try await send(text: text)
    }
    
    func receive() async throws -> String {
        guard let task else {
            throw WebSocketServiceError.socketClosed
        }
        
        let message = try await task.receive()
        
        switch message {
        case .string(let text):
            return text
            
        case .data(let data):
            guard let text = String(data: data, encoding: .utf8) else {
                throw WebSocketServiceError.invalidMessage
            }
            return text
            
        @unknown default:
            throw WebSocketServiceError.invalidMessage
        }
    }
    
    func ping() async throws {
        guard let task else {
            throw WebSocketServiceError.socketClosed
        }
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            task.sendPing { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}
