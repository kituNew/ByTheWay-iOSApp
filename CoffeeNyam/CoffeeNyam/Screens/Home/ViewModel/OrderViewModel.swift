//
//  OrderViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 11.05.2026.
//

import Foundation
import Combine

class OrderViewModel: ObservableObject {
    @Published var displayedStatus: Order.Status = .accepted
    private let orderStatusService: OrderStatusWebSocketServiceProtocol
    
    let orderId: String
    
    init(orderStatusService: OrderStatusWebSocketServiceProtocol = OrderStatusWebSocketService(), orderId: String) {
        self.orderStatusService = orderStatusService
        self.orderId = orderId
    }
    
    func startListening() {
        orderStatusService.startTracking(
            orderId: orderId,
            onStatusChange: { [weak self] status in
                guard let self else { return }
                print("Новый статус заказа:", status)

                switch status {
                case .creating:
                    self.displayedStatus = Order.Status(socketStatus: .creating)

                case .created:
                    self.displayedStatus = Order.Status(socketStatus: .created)

                case .cooking:
                    self.displayedStatus = Order.Status(socketStatus: .cooking)

                case .waiting:
                    self.displayedStatus = Order.Status(socketStatus: .waiting)

                case .done:
                    self.displayedStatus = Order.Status(socketStatus: .done)

                case .cancel:
                    self.displayedStatus = Order.Status(socketStatus: .cancel)
                }
            },
            onFailure: { error in
                print("Ошибка socket заказа:", error)
            }
        )
    }
}
