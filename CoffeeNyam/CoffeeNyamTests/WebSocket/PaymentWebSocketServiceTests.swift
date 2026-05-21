//
//  PaymentWebSocketServiceTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 15.05.2026.
//

import XCTest
import CoreLocation
@testable import CoffeeNyam

@MainActor
final class PaymentWebSocketServiceTests: XCTestCase {
    func test_waitPaymentResult_successStatus_returnsOrderIdAndDisconnects() async {
        let socket = WebSocketServiceMock(messages: ["{\"status\":\"paid\"}"])
        let sut = PaymentWebSocketService(webSocketService: socket)
        let order = makeOrder(id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!)
        let socketURL = URL(string: "ws://example.com/orders/1/pay")!
        let exp = expectation(description: "payment completion")

        var receivedResult: Result<Order, Error>?
        sut.waitPaymentResult(socketURL: socketURL, order: order) { result in
            receivedResult = result
            exp.fulfill()
        }

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(socket.connectedURLs, [socketURL])
        XCTAssertEqual(socket.disconnectCallCount, 1)

        guard let receivedResult,
              case let .success(receivedOrder) = receivedResult else {
            return XCTFail("Expected success")
        }
        XCTAssertEqual(receivedOrder.id, order.id)
    }

    func test_waitPaymentResult_ignoresInvalidAndUnknownMessagesUntilSuccess() async {
        let socket = WebSocketServiceMock(messages: [
            "not json",
            "{\"status\":\"processing\"}",
            "{\"status\":\"completed\"}"
        ])
        let sut = PaymentWebSocketService(webSocketService: socket)
        let order = makeOrder(id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!)
        let socketURL = URL(string: "ws://example.com/orders/2/pay")!
        let exp = expectation(description: "payment completion")

        var receivedResult: Result<Order, Error>?
        sut.waitPaymentResult(socketURL: socketURL, order: order) { result in
            receivedResult = result
            exp.fulfill()
        }

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(socket.receiveCallCount, 3)
        guard let receivedResult,
              case let .success(receivedOrder) = receivedResult else {
            return XCTFail("Expected success")
        }
        XCTAssertEqual(receivedOrder.id, order.id)
    }

    func test_waitPaymentResult_failureStatus_returnsFailureAndDisconnects() async {
        let socket = WebSocketServiceMock(messages: ["{\"status\":\"failed\"}"])
        let sut = PaymentWebSocketService(webSocketService: socket)
        let order = makeOrder(id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!)
        let socketURL = URL(string: "ws://example.com/orders/3/pay")!
        let exp = expectation(description: "payment completion")

        var receivedResult: Result<Order, Error>?
        sut.waitPaymentResult(socketURL: socketURL, order: order) { result in
            receivedResult = result
            exp.fulfill()
        }

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(socket.connectedURLs, [socketURL])
        XCTAssertEqual(socket.disconnectCallCount, 1)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure")
        }
    }

    func test_waitPaymentResult_receiveError_returnsFailureAndDisconnects() async {
        let socket = WebSocketServiceMock(messages: [], receiveError: WebSocketServiceError.socketClosed)
        let sut = PaymentWebSocketService(webSocketService: socket)
        let order = makeOrder(id: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!)
        let socketURL = URL(string: "ws://example.com/orders/4/pay")!
        let exp = expectation(description: "payment completion")

        var receivedResult: Result<Order, Error>?
        sut.waitPaymentResult(socketURL: socketURL, order: order) { result in
            receivedResult = result
            exp.fulfill()
        }

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(socket.disconnectCallCount, 1)
        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure")
        }
    }
}

private extension PaymentWebSocketServiceTests {
    func makeOrder(id: UUID) -> Order {
        let category = MenuCategory(id: "coffee", name: "Coffee")
        let item = MenuItem(id: "item-1", name: "Latte", price: 10, category: category)
        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 1

        return Order(
            id: id,
            cart: cart,
            cutlery: 1,
            address: Address(
                id: "address-1",
                address: "Coffee point",
                coordinates: CLLocation(latitude: 43.245, longitude: 76.87)
            ),
            deliveryAdress: nil,
            comment: nil,
            timeToGetOrder: Date(timeIntervalSince1970: 1_000),
            timeToMakeOrder: Date(timeIntervalSince1970: 900)
        )
    }
}

private final class WebSocketServiceMock: WebSocketServiceProtocol {
    private let lock = NSLock()
    private var messages: [String]
    private let receiveError: Error?

    private(set) var connectedURLs: [URL] = []
    private(set) var disconnectCallCount = 0
    private(set) var sentTexts: [String] = []
    private(set) var receiveCallCount = 0
    private(set) var pingCallCount = 0

    init(messages: [String], receiveError: Error? = nil) {
        self.messages = messages
        self.receiveError = receiveError
    }

    func connect(to url: URL) {
        withLock {
            connectedURLs.append(url)
        }
    }

    func disconnect() {
        withLock {
            disconnectCallCount += 1
        }
    }

    func send(text: String) async throws {
        withLock {
            sentTexts.append(text)
        }
    }

    func send<DataDTO: Encodable>(_ dto: DataDTO) async throws {
        let data = try JSONEncoder().encode(dto)
        let text = String(data: data, encoding: .utf8) ?? ""
        try await send(text: text)
    }

    func receive() async throws -> String {
        try await Task.sleep(nanoseconds: 1_000_000)

        return try withLock {
            receiveCallCount += 1

            if let receiveError {
                throw receiveError
            }

            guard !messages.isEmpty else {
                throw WebSocketServiceError.socketClosed
            }

            return messages.removeFirst()
        }
    }

    func ping() async throws {
        withLock {
            pingCallCount += 1
        }
    }

    private func withLock<T>(_ body: () throws -> T) rethrows -> T {
        lock.lock()
        defer { lock.unlock() }
        return try body()
    }
}
