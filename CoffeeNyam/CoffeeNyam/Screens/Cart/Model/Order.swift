//
//  Order.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 03.03.2026.
//

import Foundation

struct Order: Identifiable, Equatable, Hashable {
    let id: UUID
    let cart: OrderedMap<MenuItem, Int>
    let cutlery: Int
    let address: Address
    let deliveryAdress: String?
    let comment: String?
    let timeToGetOrder: Date
    let timeToMakeOrder: Date
    
    var status: Status = .accepted
    
    static func == (lhs: Order, rhs: Order) -> Bool {
        lhs.id == rhs.id
    }
    
    enum Status: Int, CaseIterable, Equatable {
        case accepted
        case preparing
        case readyForPickup
        case completed

        static var progressCases: [Order.Status] {
            [.accepted, .preparing, .readyForPickup, .completed]
        }

        var progressIndex: Int {
            switch self {
            case .accepted:
                return 0
            case .preparing:
                return 1
            case .readyForPickup:
                return 2
            case .completed:
                return 3
            }
        }

        var iconName: String {
            switch self {
            case .accepted:
                return "checkmark"
            case .preparing:
                return "takeoutbag.and.cup.and.straw.fill"
            case .readyForPickup:
                return "mappin.and.ellipse"
            case .completed:
                return "flag.fill"
            }
        }

        var next: Order.Status? {
            switch self {
            case .accepted:
                return .preparing
            case .preparing:
                return .readyForPickup
            case .readyForPickup:
                return .completed
            case .completed:
                return nil
            }
        }
    }
}


extension Order.Status {
    init(socketStatus: OrderSocketStatus) {
        switch socketStatus {
        case .creating:
            self = .accepted

        case .created:
            self = .accepted

        case .cooking:
            self = .preparing

        case .waiting:
            self = .readyForPickup

        case .done:
            self = .completed

        case .cancel:
            self = .completed
        }
    }
}
