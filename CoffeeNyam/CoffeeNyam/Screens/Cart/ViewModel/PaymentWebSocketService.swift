//
//  PaymentWebSocketService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation

final class PaymentWebSocketService: PaymentWebSocketServiceProtocol {
    private let webSocketService: WebSocketService
    private let decoder = JSONDecoder()
    
    init(webSocketService: WebSocketService) {
        self.webSocketService = webSocketService
    }
    
    func waitPaymentResult(
        socketURL: URL,
        orderId: UUID,
        complitionPay: @escaping (Result<UUID, Error>) -> Void
    ) {
        Task {
            await waitPaymentResult(
                socketURL: socketURL,
                orderId: orderId,
                complitionPay: complitionPay
            )
        }
    }
    
    private func waitPaymentResult(
        socketURL: URL,
        orderId: UUID,
        complitionPay: @escaping (Result<UUID, Error>) -> Void
    ) async {
        webSocketService.connect(to: socketURL)
        
        let timeoutTask = Task {
            try await Task.sleep(nanoseconds: 5 * 60 * 1_000_000_000)
            throw WebSocketServiceError.timeout
        }
        
        let receiveTask = Task {
            while !Task.isCancelled {
                let text = try await webSocketService.receive()
                
                guard let data = text.data(using: .utf8) else {
                    continue
                }
                
                guard let response = try? decoder.decode(PaymentSocketResponse.self, from: data) else {
                    continue
                }
                
                if response.isSuccess {
                    return true
                }
                
                if response.isFailure {
                    throw WebSocketServiceError.failedPayment
                }
            }
            
            throw WebSocketServiceError.socketClosed
        }
        
        do {
            let result = try await withThrowingTaskGroup(of: Bool.self) { group in
                group.addTask {
                    try await receiveTask.value
                }
                
                group.addTask {
                    _ = try await timeoutTask.value
                    return false
                }
                
                guard let firstResult = try await group.next() else {
                    throw WebSocketServiceError.socketClosed
                }
                
                group.cancelAll()
                return firstResult
            }
            
            webSocketService.disconnect()
            
            await MainActor.run {
                if result {
                    complitionPay(.success(orderId))
                } else {
                    complitionPay(.failure(CancellationError()))
                }
            }
        } catch {
            receiveTask.cancel()
            timeoutTask.cancel()
            webSocketService.disconnect()
            
            await MainActor.run {
                complitionPay(.failure(CancellationError()))
            }
        }
    }
}
