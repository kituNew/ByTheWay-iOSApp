//
//  OrderStatusWebSocketServiceTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 15.05.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class OrderStatusWebSocketServiceTests: XCTestCase {
    func test_startTracking_emitsCreatingAndDecodesPlainJSONStringAndObjectStatuses() async {
        let socket = OrderStatusWebSocketServiceMock(messages: [
            "COOKING",
            "\"WAITING\"",
            "{\"status\":\"DONE\"}"
        ])
        let sut = OrderStatusWebSocketService(webSocketService: socket)
        let exp = expectation(description: "statuses received")
        exp.expectedFulfillmentCount = 4

        var receivedStatuses: [OrderSocketStatus] = []
        sut.startTracking(
            orderId: "order-123",
            onStatusChange: { status in
                receivedStatuses.append(status)
                exp.fulfill()
            },
            onFailure: { error in
                XCTFail("Unexpected failure: \(error)")
            }
        )

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(receivedStatuses, [.creating, .cooking, .waiting, .done])
        XCTAssertEqual(socket.connectedURLs.count, 1)
        XCTAssertTrue(socket.connectedURLs.first?.absoluteString.contains("order-123") == true)
        XCTAssertGreaterThanOrEqual(socket.disconnectCallCount, 2)
    }

    func test_startTracking_invalidMessage_callsFailureAndDisconnects() async {
        let socket = OrderStatusWebSocketServiceMock(messages: ["not-a-status"])
        let sut = OrderStatusWebSocketService(webSocketService: socket)
        let statusExp = expectation(description: "creating status received")
        let failureExp = expectation(description: "failure received")

        var receivedError: Error?
        sut.startTracking(
            orderId: "order-123",
            onStatusChange: { status in
                XCTAssertEqual(status, .creating)
                statusExp.fulfill()
            },
            onFailure: { error in
                receivedError = error
                failureExp.fulfill()
            }
        )

        await fulfillment(of: [statusExp, failureExp], timeout: 1.0)

        guard let error = receivedError as? OrderStatusWebSocketError,
              case .decodingError = error else {
            return XCTFail("Expected decodingError, got \(String(describing: receivedError))")
        }
        XCTAssertGreaterThanOrEqual(socket.disconnectCallCount, 2)
    }

    func test_startTracking_disconnectsBeforeConnecting() {
        let socket = OrderStatusWebSocketServiceMock(messages: [])
        let sut = OrderStatusWebSocketService(webSocketService: socket)

        sut.startTracking(
            orderId: "order-123",
            onStatusChange: { _ in },
            onFailure: { _ in }
        )

        XCTAssertEqual(Array(socket.events.prefix(2)), ["disconnect", "connect"])
    }

    func test_stopTracking_disconnectsSocket() {
        let socket = OrderStatusWebSocketServiceMock(messages: [])
        let sut = OrderStatusWebSocketService(webSocketService: socket)

        sut.stopTracking()

        XCTAssertEqual(socket.disconnectCallCount, 1)
    }
}

private final class OrderStatusWebSocketServiceMock: WebSocketServiceProtocol {
    private let lock = NSLock()
    private var messages: [String]

    private(set) var connectedURLs: [URL] = []
    private(set) var events: [String] = []
    private(set) var disconnectCallCount = 0
    private(set) var sentTexts: [String] = []
    private(set) var receiveCallCount = 0
    private(set) var pingCallCount = 0

    init(messages: [String]) {
        self.messages = messages
    }

    func replaceMessages(_ messages: [String]) {
        withLock {
            self.messages = messages
        }
    }

    func connect(to url: URL) {
        withLock {
            events.append("connect")
            connectedURLs.append(url)
        }
    }

    func disconnect() {
        withLock {
            events.append("disconnect")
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
