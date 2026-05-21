//
//  OrderAndPaymentModelsTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 15.05.2026.
//

import XCTest
import CoreLocation
@testable import CoffeeNyam

final class OrderAndPaymentModelsTests: XCTestCase {
    func test_orderStatus_socketStatusMapping() {
        XCTAssertEqual(Order.Status(socketStatus: .creating), .accepted)
        XCTAssertEqual(Order.Status(socketStatus: .created), .accepted)
        XCTAssertEqual(Order.Status(socketStatus: .cooking), .preparing)
        XCTAssertEqual(Order.Status(socketStatus: .waiting), .readyForPickup)
        XCTAssertEqual(Order.Status(socketStatus: .done), .completed)
        XCTAssertEqual(Order.Status(socketStatus: .cancel), .completed)
    }

    func test_orderStatus_nextAndProgressIndex_followExpectedFlow() {
        XCTAssertEqual(Order.Status.progressCases, [.accepted, .preparing, .readyForPickup, .completed])

        XCTAssertEqual(Order.Status.accepted.next, .preparing)
        XCTAssertEqual(Order.Status.preparing.next, .readyForPickup)
        XCTAssertEqual(Order.Status.readyForPickup.next, .completed)
        XCTAssertNil(Order.Status.completed.next)

        XCTAssertEqual(Order.Status.accepted.progressIndex, 0)
        XCTAssertEqual(Order.Status.preparing.progressIndex, 1)
        XCTAssertEqual(Order.Status.readyForPickup.progressIndex, 2)
        XCTAssertEqual(Order.Status.completed.progressIndex, 3)
    }

    func test_orderSocketStatus_isFinalOnlyForDoneAndCancel() {
        XCTAssertFalse(OrderSocketStatus.creating.isFinal)
        XCTAssertFalse(OrderSocketStatus.created.isFinal)
        XCTAssertFalse(OrderSocketStatus.cooking.isFinal)
        XCTAssertFalse(OrderSocketStatus.waiting.isFinal)
        XCTAssertTrue(OrderSocketStatus.done.isFinal)
        XCTAssertTrue(OrderSocketStatus.cancel.isFinal)
    }

    func test_paymentSocketResponse_successStatuses() {
        ["success", "succeeded", "paid", "completed", "SUCCESS", "Paid"].forEach { status in
            let response = PaymentSocketResponse(status: status)

            XCTAssertTrue(response.isSuccess, "Expected \(status) to be success")
            XCTAssertFalse(response.isFailure, "Expected \(status) not to be failure")
        }
    }

    func test_paymentSocketResponse_failureStatuses() {
        ["failure", "failed", "cancelled", "canceled", "rejected", "error", "FAILED"].forEach { status in
            let response = PaymentSocketResponse(status: status)

            XCTAssertTrue(response.isFailure, "Expected \(status) to be failure")
            XCTAssertFalse(response.isSuccess, "Expected \(status) not to be success")
        }
    }

    func test_paymentSocketResponse_unknownStatusIsNeitherSuccessNorFailure() {
        let response = PaymentSocketResponse(status: "processing")

        XCTAssertFalse(response.isSuccess)
        XCTAssertFalse(response.isFailure)
    }

    func test_orderRequest_pickup_mapsCartToPositionsAndUsesRestaurantAddress() {
        let topping = Topping(id: "topping-1", name: "Milk", price: 20)
        let item = makeItem(id: "item-1", name: "Latte", toppings: [topping])
        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 2
        let order = Order(
            id: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!,
            cart: cart,
            cutlery: 3,
            address: makeAddress(title: "Coffee point"),
            deliveryAdress: nil,
            comment: "No sugar",
            timeToGetOrder: Date(timeIntervalSince1970: 1000),
            timeToMakeOrder: Date(timeIntervalSince1970: 900)
        )

        let request = OrderRequest(order: order)

        XCTAssertEqual(request.type, "pickup")
        XCTAssertEqual(request.address, "Coffee point")
        XCTAssertEqual(request.cutlery, 3)
        XCTAssertEqual(request.comment, "No sugar")
        XCTAssertEqual(request.positions.count, 1)
        XCTAssertEqual(request.positions.first?.item_id, "item-1")
        XCTAssertEqual(request.positions.first?.quantity, "2")
        XCTAssertEqual(request.positions.first?.toppings, ["topping-1"])
    }

    func test_orderRequest_delivery_usesDeliveryAddress() {
        let item = makeItem(id: "item-1", name: "Latte")
        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 1
        let order = Order(
            id: UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!,
            cart: cart,
            cutlery: 1,
            address: makeAddress(title: "Restaurant address"),
            deliveryAdress: "Customer address",
            comment: nil,
            timeToGetOrder: Date(timeIntervalSince1970: 1000),
            timeToMakeOrder: Date(timeIntervalSince1970: 900)
        )

        let request = OrderRequest(order: order)

        XCTAssertEqual(request.type, "delivery")
        XCTAssertEqual(request.address, "Customer address")
        XCTAssertEqual(request.positions.first?.item_id, "item-1")
        XCTAssertEqual(request.positions.first?.quantity, "1")
        XCTAssertEqual(request.positions.first?.toppings, [])
    }
}

private extension OrderAndPaymentModelsTests {
    func makeItem(
        id: String,
        name: String,
        toppings: [Topping] = []
    ) -> MenuItem {
        MenuItem(
            id: id,
            name: name,
            price: 250,
            category: MenuCategory(id: "coffee", name: "Coffee"),
            toppings: toppings,
            cookingTime: 7
        )
    }

    func makeAddress(title: String) -> Address {
        Address(
            id: title,
            address: title,
            coordinates: CLLocation(latitude: 43.245000, longitude: 76.870000)
        )
    }
}
