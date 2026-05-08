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
    private var networkService: NetworkServiceMock!

    override func setUp() {
        super.setUp()
        networkService = NetworkServiceMock()
        sut = CartViewModel(networkService: networkService)
        sut.nearestAddress = nil
    }

    override func tearDown() {
        sut.nearestAddress = nil
        sut = nil
        networkService = nil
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

    func test_loadMockAddress_withUserLocation_selectsNearestAddress() async {
        let userLocation = CLLocation(latitude: 43.245000, longitude: 76.870000)

        sut.loadMockAddress(userLocation: userLocation)
        await waitUntilAddressesLoaded()

        XCTAssertEqual(sut.addresses.count, 2)
        XCTAssertEqual(sut.address?.id, "1")
        XCTAssertEqual(sut.address?.address, "Mock Address1")
        XCTAssertEqual(sut.nearestAddress?.id, "1")
    }

    func test_loadMockAddress_withoutUserLocation_keepsAddressNil() async {
        sut.loadMockAddress(userLocation: nil)
        await waitUntilAddressesLoaded()

        XCTAssertEqual(sut.addresses.count, 2)
        XCTAssertNil(sut.address)
        XCTAssertNil(sut.nearestAddress)
    }

    func test_makeOrder_pickup_usesSelectedAddress() {
        let selectedAddress = makeAddress(id: "10", title: "Pickup Address")
        let fallbackAddress = makeAddress(id: "11", title: "Fallback Address")
        let item = makeItem(id: "1", name: "Latte", price: 10, cookingTime: 5)

        sut.addresses = [fallbackAddress]
        sut.address = selectedAddress
        sut.cutlery = 3
        sut.comment = "No sugar"
        sut.deliveryAddress = "Should be ignored for pickup"
        sut.timeToGetOrder = nil
        sut.add(item)

        let order = sut.makeOrder(mode: .pickup)

        XCTAssertEqual(order.address, selectedAddress)
        XCTAssertNil(order.deliveryAdress)
        XCTAssertEqual(order.cutlery, 3)
        XCTAssertEqual(order.comment, "No sugar")
        XCTAssertEqual(order.cart[item], 1)
    }

    func test_makeOrder_delivery_prefersNearestAddress() {
        let nearest = makeAddress(id: "1", title: "Nearest")
        let selected = makeAddress(id: "2", title: "Selected")
        let fallback = makeAddress(id: "3", title: "Fallback")
        let item = makeItem(id: "1", name: "Latte", price: 10, cookingTime: 5)

        sut.nearestAddress = nearest
        sut.addresses = [fallback]
        sut.address = selected
        sut.deliveryAddress = "My home"
        sut.comment = "Ring the bell"
        sut.add(item)

        let order = sut.makeOrder(mode: .delivery)

        XCTAssertEqual(order.address, nearest)
        XCTAssertEqual(order.deliveryAdress, "My home")
        XCTAssertEqual(order.comment, "Ring the bell")
        XCTAssertEqual(order.cart[item], 1)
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

    func waitUntilAddressesLoaded(
        timeoutNanoseconds: UInt64 = 300_000_000
    ) async {
        let deadline = DispatchTime.now().uptimeNanoseconds + timeoutNanoseconds

        while sut.addresses.isEmpty && DispatchTime.now().uptimeNanoseconds < deadline {
            await Task.yield()
        }
    }
}

private final class NetworkServiceMock: NetworkServiceProtocol {
    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        throw MockError.unimplemented
    }

    enum MockError: Error {
        case unimplemented
    }
}
