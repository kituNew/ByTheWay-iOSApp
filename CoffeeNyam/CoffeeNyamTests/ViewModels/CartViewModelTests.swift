//
//  CartViewModelTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
import CoreLocation
@testable import CoffeeNyam

@MainActor
final class CartViewModelTests: XCTestCase {
    private var sut: CartViewModel!
    private var networkService: NetworkServiceSpy!
    private var paymentService: PaymentWebSocketServiceSpy!

    override func setUp() {
        super.setUp()
        networkService = NetworkServiceSpy()
        paymentService = PaymentWebSocketServiceSpy()
        sut = CartViewModel(
            networkService: networkService,
            paymentService: paymentService
        )
        sut.nearestAddress = nil
    }

    override func tearDown() {
        sut.nearestAddress = nil
        sut = nil
        networkService = nil
        paymentService = nil
        super.tearDown()
    }

    func test_add_addsNewItemWithCountOne() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.add(item)

        XCTAssertEqual(sut.items[item], 1)
        XCTAssertEqual(sut.countItems(item), 1)
    }

    func test_add_sameItemTwice_incrementsCount() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.add(item)
        sut.add(item)

        XCTAssertEqual(sut.items[item], 2)
        XCTAssertEqual(sut.countItems(item), 2)
    }

    func test_updateCart_positiveQuantity_increasesCount() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.updateCart(item, 2)

        XCTAssertEqual(sut.items[item], 2)
        XCTAssertEqual(sut.countItems(item), 2)
    }

    func test_updateCart_negativeQuantity_decreasesCountForMatchingName() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.add(item)
        sut.add(item)

        sut.updateCart(item, -1)

        XCTAssertEqual(sut.items[item], 1)
        XCTAssertEqual(sut.countItems(item), 1)
    }

    func test_updateCart_negativeQuantity_removesItemAtZero() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.add(item)

        sut.updateCart(item, -1)

        XCTAssertNil(sut.items[item])
        XCTAssertEqual(sut.countItems(item), 0)
        XCTAssertTrue(sut.items.isEmpty)
    }

    func test_countItems_returnsSumForSameName() {
        let first = makeItem(
            id: "1",
            name: "Latte",
            price: 10,
            toppings: [makeTopping(id: "t1", name: "Milk", price: 2)]
        )
        let second = makeItem(
            id: "2",
            name: "Latte",
            price: 10,
            toppings: [makeTopping(id: "t2", name: "Caramel", price: 3)]
        )

        sut.add(first)
        sut.add(first)
        sut.add(second)

        XCTAssertEqual(sut.countItems(first), 3)
        XCTAssertEqual(sut.countItems(second), 3)
    }

    func test_pricePerItem_includesToppings() {
        let item = makeItem(
            id: "1",
            name: "Latte",
            price: 10,
            toppings: [
                makeTopping(id: "t1", name: "Milk", price: 2),
                makeTopping(id: "t2", name: "Syrup", price: 3)
            ]
        )

        let result = sut.pricePerItem(item, 2)

        XCTAssertEqual(result, 30, accuracy: 0.0001)
    }

    func test_summCount_sumsAllItems() {
        let latte = makeItem(
            id: "1",
            name: "Latte",
            price: 10,
            toppings: [makeTopping(id: "t1", name: "Milk", price: 2)]
        )
        let tea = makeItem(
            id: "2",
            name: "Tea",
            price: 5,
            toppings: []
        )

        sut.updateCart(latte, 2) // 2 * 12 = 24
        sut.updateCart(tea, 3)   // 3 * 5 = 15

        XCTAssertEqual(sut.summCount, 39)
    }

    func test_timeToCook_returnsMaximumCountTimesCookingTime() {
        let latte = makeItem(id: "1", name: "Latte", price: 10, cookingTime: 7)
        let tea = makeItem(id: "2", name: "Tea", price: 5, cookingTime: 3)

        sut.updateCart(latte, 2) // 14
        sut.updateCart(tea, 5)   // 15

        XCTAssertEqual(sut.timeToCook, 15)
    }

    func test_loadAddress_withUserLocation_selectsNearestAddressFromBackend() async {
        networkService.addressesResponse = [
            AddressDTO(
                address: "Far address",
                coorditnates: CodeitnatesDTO(lat: 56.752222, lng: 37.615556)
            ),
            AddressDTO(
                address: "Near address",
                coorditnates: CodeitnatesDTO(lat: 43.245000, lng: 76.870000)
            )
        ]
        let userLocation = CLLocation(latitude: 43.245000, longitude: 76.870000)

        sut.loadAddress(userLocation: userLocation) {
            XCTFail("Failure closure should not be called")
        }

        await waitUntil { self.sut.addresses.count == 2 }

        XCTAssertEqual(networkService.addressRequestCount, 1)
        XCTAssertEqual(sut.addresses.map(\.address), ["Far address", "Near address"])
        XCTAssertEqual(sut.address?.address, "Near address")
    }

    func test_loadAddress_withoutUserLocation_loadsAddressesAndKeepsSelectedAddressNil() async {
        networkService.addressesResponse = [
            AddressDTO(
                address: "Pickup address",
                coorditnates: CodeitnatesDTO(lat: 43.245000, lng: 76.870000)
            )
        ]

        sut.loadAddress(userLocation: nil) {
            XCTFail("Failure closure should not be called")
        }

        await waitUntil { self.sut.addresses.count == 1 }

        XCTAssertEqual(networkService.addressRequestCount, 1)
        XCTAssertEqual(sut.addresses.first?.address, "Pickup address")
        XCTAssertNil(sut.address)
    }

    func test_loadAddress_failure_callsFailureClosure() async {
        let exp = expectation(description: "failure called")
        networkService.error = MockError.sample

        sut.loadAddress(userLocation: nil) {
            exp.fulfill()
        }

        await fulfillment(of: [exp], timeout: 1.0)
        XCTAssertEqual(networkService.addressRequestCount, 1)
        XCTAssertTrue(sut.addresses.isEmpty)
    }

    func test_loadMockAddress_withUserLocation_selectsNearestAddress() async {
        let userLocation = CLLocation(latitude: 43.245000, longitude: 76.870000)

        sut.loadMockAddress(userLocation: userLocation) {
            XCTFail("Failure closure should not be called")
        }
        await waitUntil { self.sut.addresses.count == 2 }

        XCTAssertEqual(sut.addresses.count, 2)
        XCTAssertEqual(sut.address?.id, "1")
        XCTAssertEqual(sut.address?.address, "Красный проспект 33")
        XCTAssertEqual(sut.nearestAddress?.id, "1")
    }

    func test_loadMockAddress_withoutUserLocation_callsFailureAndKeepsAddressNil() async {
        let exp = expectation(description: "failure called")

        sut.loadMockAddress(userLocation: nil) {
            exp.fulfill()
        }
        await fulfillment(of: [exp], timeout: 1.5)

        XCTAssertEqual(sut.addresses.count, 2)
        XCTAssertNil(sut.address)
        XCTAssertNil(sut.nearestAddress)
    }

    func test_makeOrder_pickup_usesSelectedAddress() throws {
        let selectedAddress = makeAddress(id: "10", title: "Pickup Address")
        let fallbackAddress = makeAddress(id: "11", title: "Fallback Address")
        let item = makeItem(id: "1", name: "Latte", price: 10, cookingTime: 5)
        let id = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!

        sut.mode = .pickup
        sut.addresses = [fallbackAddress]
        sut.address = selectedAddress
        sut.cutlery = 3
        sut.comment = "No sugar"
        sut.deliveryAddress = "Should be ignored for pickup"
        sut.timeToGetOrder = nil
        sut.add(item)

        let order = try sut.makeOrder(id: id)

        XCTAssertEqual(order.id, id)
        XCTAssertEqual(order.address, selectedAddress)
        XCTAssertNil(order.deliveryAdress)
        XCTAssertEqual(order.cutlery, 3)
        XCTAssertEqual(order.comment, "No sugar")
        XCTAssertEqual(order.cart[item], 1)
    }

    func test_makeOrder_delivery_prefersNearestAddress() throws {
        let nearest = makeAddress(id: "1", title: "Nearest")
        let selected = makeAddress(id: "2", title: "Selected")
        let fallback = makeAddress(id: "3", title: "Fallback")
        let item = makeItem(id: "1", name: "Latte", price: 10, cookingTime: 5)
        let id = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!

        sut.mode = .delivery
        sut.nearestAddress = nearest
        sut.addresses = [fallback]
        sut.address = selected
        sut.deliveryAddress = "My home"
        sut.comment = "Ring the bell"
        sut.add(item)

        let order = try sut.makeOrder(id: id)

        XCTAssertEqual(order.id, id)
        XCTAssertEqual(order.address, nearest)
        XCTAssertEqual(order.deliveryAdress, "My home")
        XCTAssertEqual(order.comment, "Ring the bell")
        XCTAssertEqual(order.cart[item], 1)
    }

    func test_makeOrder_whenSelectedAddressExistsAndAddressesAreEmpty_usesSelectedAddress() throws {
        let selectedAddress = makeAddress(id: "1", title: "Selected")
        let item = makeItem(id: "1", name: "Latte", price: 10)
        let id = UUID(uuidString: "55555555-5555-5555-5555-555555555555")!

        sut.mode = .pickup
        sut.addresses = []
        sut.address = selectedAddress
        sut.add(item)

        let order = try sut.makeOrder(id: id)

        XCTAssertEqual(order.id, id)
        XCTAssertEqual(order.address, selectedAddress)
    }

    func test_makeOrder_whenNoAddressCanBeResolved_throws() {
        sut.mode = .pickup
        sut.addresses = []
        sut.address = nil
        sut.nearestAddress = nil

        XCTAssertThrowsError(try sut.makeOrder())
    }

    func test_resetInformation_clearsCartCommentDeliveryText() {
        let nearest = makeAddress(id: "1", title: "Nearest")
        let fallback = makeAddress(id: "2", title: "Fallback")
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.nearestAddress = nearest
        sut.addresses = [fallback]
        sut.add(item)
        sut.cutlery = 4
        sut.deliveryAddress = "Some address"
        sut.comment = "Call me"
        sut.timeToGetOrder = nil

        sut.resetInformation()

        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertEqual(sut.cutlery, 1)
        XCTAssertEqual(sut.address, nearest)
        XCTAssertEqual(sut.deliveryAddress, "")
        XCTAssertEqual(sut.comment, "")
        XCTAssertNotNil(sut.timeToGetOrder)
    }

    func test_resetInformation_whenAddressesAreEmpty_doesNotCrashAndClearsAddress() {
        let item = makeItem(id: "1", name: "Latte", price: 10)

        sut.addresses = []
        sut.address = makeAddress(id: "1", title: "Selected")
        sut.nearestAddress = nil
        sut.add(item)

        sut.resetInformation()

        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertNil(sut.address)
        XCTAssertEqual(sut.cutlery, 1)
        XCTAssertEqual(sut.deliveryAddress, "")
        XCTAssertEqual(sut.comment, "")
    }

    func test_sendOrder_success_returnsPaymentURLAndOrder() {
        let exp = expectation(description: "sendOrder completion")
        let address = makeAddress(id: "1", title: "Pickup")
        let item = makeItem(id: "item-1", name: "Latte", price: 10)
        let orderId = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
        let paymentURL = "https://pay.example.com/order"

        sut.mode = .pickup
        sut.addresses = [address]
        sut.address = address
        sut.add(item)
        networkService.orderResponse = OrderDTO(
            id: orderId.uuidString,
            url: paymentURL
        )

        var receivedResult: Result<(URL, Order), Error>?
        sut.sendOrder { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        XCTAssertEqual(networkService.orderRequestCount, 1)
        XCTAssertEqual(networkService.lastOrderRequest?.positions.first?.item_id, "item-1")
        XCTAssertEqual(networkService.lastOrderRequest?.positions.first?.quantity, "1")

        guard let receivedResult,
              case let .success((url, order)) = receivedResult else {
            return XCTFail("Expected success result")
        }

        XCTAssertEqual(url.absoluteString, paymentURL)
        XCTAssertEqual(order.id, orderId)
        XCTAssertEqual(order.address, address)
        XCTAssertEqual(order.cart[item], 1)
    }

    func test_sendOrder_invalidBackendURLOrId_returnsFailure() {
        let exp = expectation(description: "sendOrder completion")
        let address = makeAddress(id: "1", title: "Pickup")
        let item = makeItem(id: "item-1", name: "Latte", price: 10)

        sut.addresses = [address]
        sut.address = address
        sut.add(item)
        networkService.orderResponse = OrderDTO(
            id: "not-a-uuid",
            url: "https://pay.example.com/order"
        )

        var receivedResult: Result<(URL, Order), Error>?
        sut.sendOrder { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure result")
        }
        XCTAssertEqual(networkService.orderRequestCount, 1)
    }

    func test_sendOrder_whenMakeOrderThrows_returnsFailureAndDoesNotCallNetwork() {
        let exp = expectation(description: "sendOrder completion")

        sut.addresses = []
        sut.address = nil
        sut.nearestAddress = nil

        var receivedResult: Result<(URL, Order), Error>?
        sut.sendOrder { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure result")
        }
        XCTAssertEqual(networkService.orderRequestCount, 0)
    }

    func test_pay_success_opensPaymentURLAndSubscribesToPaymentSocket() {
        let exp = expectation(description: "pay completion")
        let address = makeAddress(id: "1", title: "Pickup")
        let item = makeItem(id: "item-1", name: "Latte", price: 10)
        let orderId = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!
        let paymentURL = URL(string: "https://pay.example.com/order")!

        sut.addresses = [address]
        sut.address = address
        sut.add(item)
        networkService.orderResponse = OrderDTO(
            id: orderId.uuidString,
            url: paymentURL.absoluteString
        )
        paymentService.resultToReturn = .success(makeOrder(id: orderId, address: address, item: item))

        var openedURL: URL?
        var receivedResult: Result<Order, Error>?
        sut.pay(
            openURL: { openedURL = $0 },
            complitionPay: { result in
                receivedResult = result
                exp.fulfill()
            }
        )

        wait(for: [exp], timeout: 1.0)

        XCTAssertEqual(openedURL, paymentURL)
        XCTAssertEqual(paymentService.waitPaymentResultCallCount, 1)
        XCTAssertEqual(paymentService.lastOrderId, orderId)
        XCTAssertTrue(paymentService.lastSocketURL?.absoluteString.contains(orderId.uuidString) == true)

        guard let receivedResult,
              case let .success(order) = receivedResult else {
            return XCTFail("Expected payment success")
        }
        XCTAssertEqual(order.id, orderId)
        XCTAssertEqual(order.address, address)
    }
}

// MARK: - Helpers

private extension CartViewModelTests {
    func makeTopping(
        id: String,
        name: String,
        price: Double
    ) -> Topping {
        Topping(id: id, name: name, price: price)
    }

    func makeItem(
        id: String,
        name: String,
        price: Double,
        category: MenuCategory = MenuCategory(id: "coffee", name: "Coffee"),
        toppings: [Topping] = [],
        cookingTime: Int = 25
    ) -> MenuItem {
        MenuItem(
            id: id,
            name: name,
            price: price,
            category: category,
            toppings: toppings,
            cookingTime: cookingTime
        )
    }

    func makeAddress(
        id: String,
        title: String,
        latitude: Double = 43.245000,
        longitude: Double = 76.870000
    ) -> Address {
        Address(
            id: id,
            address: title,
            coordinates: CLLocation(latitude: latitude, longitude: longitude)
        )
    }

    func makeOrder(id: UUID, address: Address, item: MenuItem) -> Order {
        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 1

        return Order(
            id: id,
            cart: cart,
            cutlery: 1,
            address: address,
            deliveryAdress: nil,
            comment: nil,
            timeToGetOrder: Date(timeIntervalSince1970: 1_000),
            timeToMakeOrder: Date(timeIntervalSince1970: 900)
        )
    }

    func waitUntil(
        timeoutNanoseconds: UInt64 = 1_500_000_000,
        condition: @escaping () -> Bool
    ) async {
        let deadline = DispatchTime.now().uptimeNanoseconds + timeoutNanoseconds

        while !condition() && DispatchTime.now().uptimeNanoseconds < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }
}

private enum MockError: Error {
    case sample
}

private final class NetworkServiceSpy: NetworkServiceProtocol {
    var error: Error?

    var addressesResponse: [AddressDTO] = []
    var orderResponse: OrderDTO?

    var addressRequestCount = 0
    var orderRequestCount = 0
    var lastOrderRequest: OrderRequest?

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        if endpoint is AddressEndpoint {
            addressRequestCount += 1
            if let error { throw error }
            return addressesResponse as! Response
        }

        if endpoint is OrderEndpoint {
            orderRequestCount += 1
            lastOrderRequest = requestDTO as? OrderRequest
            if let error { throw error }
            guard let orderResponse else {
                fatalError("orderResponse was not set")
            }
            return orderResponse as! Response
        }

        fatalError("Unexpected endpoint: \(type(of: endpoint))")
    }
}

private final class PaymentWebSocketServiceSpy: PaymentWebSocketServiceProtocol {
    var resultToReturn: Result<Order, Error>?

    private(set) var waitPaymentResultCallCount = 0
    private(set) var lastSocketURL: URL?
    private(set) var lastOrderId: UUID?
    private(set) var lastOrder: Order?

    func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    ) {
        waitPaymentResultCallCount += 1
        lastSocketURL = socketURL
        lastOrderId = order.id
        lastOrder = order
        complitionPay(resultToReturn ?? .success(order))
    }
}
