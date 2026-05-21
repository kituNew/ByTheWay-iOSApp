//
//  OrderViewModelTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 15.05.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class OrderViewModelTests: XCTestCase {
    private var service: OrderStatusWebSocketServiceSpy!
    private var sut: OrderViewModel!

    override func setUp() {
        super.setUp()
        service = OrderStatusWebSocketServiceSpy()
        sut = OrderViewModel(
            orderStatusService: service,
            orderId: "order-123"
        )
    }

    override func tearDown() {
        sut = nil
        service = nil
        super.tearDown()
    }

    func test_startListening_startsTrackingExpectedOrderId() {
        sut.startListening()

        XCTAssertEqual(service.startTrackingCallCount, 1)
        XCTAssertEqual(service.receivedOrderId, "order-123")
    }

    func test_startListening_mapsSocketStatusesToDisplayedStatus() {
        sut.startListening()

        service.emit(.creating)
        XCTAssertEqual(sut.displayedStatus, .accepted)

        service.emit(.created)
        XCTAssertEqual(sut.displayedStatus, .accepted)

        service.emit(.cooking)
        XCTAssertEqual(sut.displayedStatus, .preparing)

        service.emit(.waiting)
        XCTAssertEqual(sut.displayedStatus, .readyForPickup)

        service.emit(.done)
        XCTAssertEqual(sut.displayedStatus, .completed)

        service.emit(.cancel)
        XCTAssertEqual(sut.displayedStatus, .completed)
    }

    func test_startListening_failureDoesNotChangeCurrentDisplayedStatus() {
        sut.displayedStatus = .preparing
        sut.startListening()

        service.emitFailure(MockError.sample)

        XCTAssertEqual(sut.displayedStatus, .preparing)
    }
}

private enum MockError: Error {
    case sample
}

private final class OrderStatusWebSocketServiceSpy: OrderStatusWebSocketServiceProtocol {
    private(set) var startTrackingCallCount = 0
    private(set) var stopTrackingCallCount = 0
    private(set) var receivedOrderId: String?

    private var onStatusChange: ((OrderSocketStatus) -> Void)?
    private var onFailure: ((Error) -> Void)?

    func startTracking(
        orderId: String,
        onStatusChange: @escaping (OrderSocketStatus) -> Void,
        onFailure: @escaping (Error) -> Void
    ) {
        startTrackingCallCount += 1
        receivedOrderId = orderId
        self.onStatusChange = onStatusChange
        self.onFailure = onFailure
    }

    func stopTracking() {
        stopTrackingCallCount += 1
    }

    func emit(_ status: OrderSocketStatus) {
        onStatusChange?(status)
    }

    func emitFailure(_ error: Error) {
        onFailure?(error)
    }
}
