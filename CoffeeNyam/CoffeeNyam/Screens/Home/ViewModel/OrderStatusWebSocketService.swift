//
//  OrderStatusWebSocketService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation


final class OrderStatusWebSocketService: OrderStatusWebSocketServiceProtocol {
    private let webSocketService: WebSocketServiceProtocol
    private let decoder = JSONDecoder()

    private var listeningTask: Task<Void, Never>?

    init(
        webSocketService: WebSocketServiceProtocol = WebSocketService()
    ) {
        self.webSocketService = webSocketService
    }

    func startTracking(
        orderId: String,
        onStatusChange: @escaping (OrderSocketStatus) -> Void,
        onFailure: @escaping (Error) -> Void
    ) {
        stopTracking()

        Task { @MainActor in
            onStatusChange(.creating)
        }

        if let socketURL = URL(string: (APIRoutes().socketURLString + APIRoutes().supscribeToStatusOfOrder).replacingOccurrences(of: "<orderId>", with: orderId)) {
            
            webSocketService.connect(to: socketURL)
            
            listeningTask = Task { [weak self] in
                await self?.listen(
                    onStatusChange: onStatusChange,
                    onFailure: onFailure
                )
            }
        } else {
            onFailure(OrderStatusWebSocketError.invalidURL)
        }
    }

    func stopTracking() {
        listeningTask?.cancel()
        listeningTask = nil

        webSocketService.disconnect()
    }

    private func listen(
        onStatusChange: @escaping (OrderSocketStatus) -> Void,
        onFailure: @escaping (Error) -> Void
    ) async {
        defer {
            webSocketService.disconnect()
        }

        do {
            while !Task.isCancelled {
                let text = try await webSocketService.receive()
                let status = try decodeStatus(from: text)

                await MainActor.run {
                    onStatusChange(status)
                }

                if status.isFinal {
                    break
                }
            }
        } catch {
            guard !Task.isCancelled else { return }

            await MainActor.run {
                onFailure(error)
            }
        }
    }

    private func decodeStatus(from text: String) throws -> OrderSocketStatus {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // COOKING
        if let status = OrderSocketStatus(rawValue: trimmedText.uppercased()) {
            return status
        }

        guard let data = trimmedText.data(using: .utf8) else {
            throw OrderStatusWebSocketError.invalidMessage
        }

        // "COOKING"
        if let status = try? decoder.decode(OrderSocketStatus.self, from: data) {
            return status
        }

        // { "status": "COOKING" }
        if let response = try? decoder.decode(OrderStatusSocketResponse.self, from: data) {
            return response.status
        }

        throw OrderStatusWebSocketError.decodingError
    }
}
