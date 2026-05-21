//
//  PaymentWebSocketService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation

final class PaymentWebSocketService: PaymentWebSocketServiceProtocol {
    private let webSocketService: WebSocketServiceProtocol
    private let decoder = JSONDecoder()
    
    init(webSocketService: WebSocketServiceProtocol) {
        self.webSocketService = webSocketService
    }
    
    func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    ) {
        Task {
            await waitPaymentResult(
                socketURL: socketURL,
                order: order,
                complitionPay: complitionPay
            )
        }
    }
    
    private func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    ) async {
        webSocketService.connect(to: socketURL)
        
        do {
            let isSuccess = try await withThrowingTaskGroup(of: Bool.self) { group in
                group.addTask { [webSocketService, decoder] in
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
                
                group.addTask {
                    try await Task.sleep(nanoseconds: 5 * 60 * 1_000_000_000)
                    throw WebSocketServiceError.timeout
                }
                
                guard let result = try await group.next() else {
                    throw WebSocketServiceError.socketClosed
                }
                
                group.cancelAll()
                return result
            }
            
            webSocketService.disconnect()
            
            await MainActor.run {
                if isSuccess {
                    complitionPay(.success(order))
                } else {
                    complitionPay(.failure(CancellationError()))
                }
            }
        } catch {
            webSocketService.disconnect()
            
            await MainActor.run {
                complitionPay(.failure(error))
            }
        }
    }
}
