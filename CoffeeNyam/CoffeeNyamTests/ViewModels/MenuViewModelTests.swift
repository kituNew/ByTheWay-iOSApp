//
//  MenuViewModelTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class MenuViewModelTests: XCTestCase {
    private var sut: MenuViewModel!
    private var networkService: NetworkServiceMock!

    override func setUp() {
        super.setUp()
        networkService = NetworkServiceMock()
        sut = MenuViewModel(networkService: networkService)
    }

    override func tearDown() {
        sut = nil
        networkService = nil
        super.tearDown()
    }

    func test_isDisableProfileButton_returnsTrueWhileLoadingOrWhenErrorExists() {
        XCTAssertFalse(sut.isDisableProfileButton)

        sut.isLoadingItems = true
        XCTAssertTrue(sut.isDisableProfileButton)

        sut.isLoadingItems = false
        sut.errorItems = MockError.sample
        XCTAssertTrue(sut.isDisableProfileButton)
    }

    func test_load_populatesCategoriesItemsSlidesAndGroupedItems() async {
        sut.load()
        await waitUntilLoaded(timeoutNanoseconds: 3_000_000_000)

        XCTAssertEqual(sut.categories.count, 3)
        XCTAssertEqual(sut.items.count, 12)
        XCTAssertEqual(sut.slides.count, 3)
        XCTAssertEqual(sut.categoryToToppings.count, 3)

        XCTAssertEqual(sut.gruppedItems["0"]?.count, 4)
        XCTAssertEqual(sut.gruppedItems["1"]?.count, 4)
        XCTAssertEqual(sut.gruppedItems["2"]?.count, 4)
        XCTAssertFalse(sut.isLoadingItems)
    }

    func test_load_buildsCategoryToToppingsDictionary() async {
        sut.load()
        await waitUntilLoaded(timeoutNanoseconds: 3_000_000_000)

        XCTAssertEqual(sut.categoryToToppings["0"]?.name, "Вторые блюда")
        XCTAssertEqual(sut.categoryToToppings["1"]?.name, "Шаурма")
        XCTAssertEqual(sut.categoryToToppings["2"]?.name, "Напитки")

        XCTAssertEqual(sut.categoryToToppings["0"]?.toppings.count, 6)
        XCTAssertEqual(sut.categoryToToppings["1"]?.toppings.count, 1)
        XCTAssertEqual(sut.categoryToToppings["2"]?.toppings.count, 0)
    }

    func test_setOrder_updatesCurrentOrder() {
        let order = makeOrder()

        sut.setOrder(order)

        XCTAssertEqual(sut.currentOrder, order)
    }

    func test_getExtendentItem_whenItemExists_returnsItemWithMockDescriptionAndWeight() {
        let item = makeMenuItem()
        sut.items = [item]
        sut.gruppedItems = Dictionary(grouping: sut.items, by: { $0.category.id })

        let exp = expectation(description: "completion called")
        var receivedResult: Result<MenuItem, Error>?

        sut.getExtendentItem(item: item) { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case let .success(received) = receivedResult else {
            return XCTFail("Expected success")
        }

        XCTAssertEqual(received.id, item.id)
        XCTAssertEqual(received.name, item.name)
        XCTAssertEqual(received.description, "Ням-ням")
        XCTAssertEqual(received.weight, 300)
        XCTAssertEqual(sut.items.first?.description, "Ням-ням")
        XCTAssertEqual(sut.gruppedItems[item.category.id]?.first?.weight, 300)
    }

    func test_getExtendentItem_whenItemDoesNotExist_returnsFailure() {
        let item = makeMenuItem()

        let exp = expectation(description: "completion called")
        var receivedResult: Result<MenuItem, Error>?

        sut.getExtendentItem(item: item) { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure")
        }
        XCTAssertTrue(sut.items.isEmpty)
    }

    func test_loadMenu_success_mapsDTOToPublishedState() async {
        networkService.menuDTO = makeMenuDTO()

        sut.loadMenu()
        await waitUntilLoaded()

        XCTAssertEqual(sut.slides.count, 2)
        XCTAssertEqual(sut.slides.map(\.id), ["promo-1", "promo-2"])
        XCTAssertEqual(sut.slides.map(\.imageUrl), ["https://cdn/promo1.png", "https://cdn/promo2.png"])

        XCTAssertEqual(sut.categories.count, 2)
        XCTAssertEqual(sut.categories.map(\.id), ["c2", "c1"])
        XCTAssertEqual(sut.categories.map(\.name), ["Desserts", "Coffee"])

        XCTAssertEqual(sut.categoryToToppings["c1"]?.toppings.count, 1)
        XCTAssertEqual(sut.categoryToToppings["c1"]?.toppings.first?.name, "Milk")
        XCTAssertEqual(sut.categoryToToppings["c1"]?.toppings.first?.price, 20)

        XCTAssertEqual(sut.items.count, 3)
        XCTAssertEqual(sut.items.map(\.id), ["i3", "i2", "i1"])
        XCTAssertEqual(sut.items[2].name, "Latte")
        XCTAssertEqual(sut.items[2].price, 250)
        XCTAssertEqual(sut.items[2].category.id, "c1")
        XCTAssertEqual(sut.items[2].imageURL, "https://cdn/latte.png")
        XCTAssertEqual(sut.items[2].available, true)
        XCTAssertEqual(sut.items[2].cookingTime, 7)

        XCTAssertEqual(sut.gruppedItems["c1"]?.count, 2)
        XCTAssertEqual(sut.gruppedItems["c2"]?.count, 1)
        XCTAssertFalse(sut.isLoadingItems)
        XCTAssertNil(sut.errorItems)
    }

    func test_loadMenu_unknownCategory_fallsBackToFirstReversedCategory() async {
        networkService.menuDTO = makeMenuDTOWithUnknownCategory()

        sut.loadMenu()
        await waitUntilLoaded()

        XCTAssertEqual(sut.categories.first?.id, "c1")
        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items.first?.category.id, "c1")
        XCTAssertEqual(sut.gruppedItems["c1"]?.count, 1)
    }

    func test_loadMenu_whenCategoriesAreEmpty_setsErrorAndDoesNotCrash() async {
        networkService.menuDTO = makeMenuDTOWithEmptyCategoriesAndItem()

        sut.loadMenu()
        await waitUntil { self.sut.isLoadingItems == false }

        XCTAssertTrue(sut.categories.isEmpty)
        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertTrue(sut.gruppedItems.isEmpty)
        XCTAssertNotNil(sut.errorItems)
        XCTAssertFalse(sut.isLoadingItems)
    }

    func test_loadMenu_failure_setsErrorAndStopsLoading() async {
        networkService.error = MockError.sample
        XCTAssertTrue(sut.categories.isEmpty)
        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertTrue(sut.slides.isEmpty)
        XCTAssertTrue(sut.gruppedItems.isEmpty)

        sut.loadMenu()
        await waitUntil { self.sut.isLoadingItems == false }

        XCTAssertTrue(sut.categories.isEmpty)
        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertTrue(sut.slides.isEmpty)
        XCTAssertTrue(sut.gruppedItems.isEmpty)
        XCTAssertNotNil(sut.errorItems)
        XCTAssertFalse(sut.isLoadingItems)
    }

    func test_getRealExtendentItem_success_updatesStoredItemAndReturnsMappedMenuItem() {
        let item = makeMenuItem()
        sut.items = [item]
        sut.gruppedItems = Dictionary(grouping: sut.items, by: { $0.category.id })
        networkService.menuExtentionItemDTO = MenuExtentionItemDTO(
            id: "i1",
            name: "Latte XL",
            price: 320,
            category_id: "c1",
            category_name: "Coffee",
            image: "https://cdn/latte-xl.png",
            imagePlaseholder: "FoodMock",
            availability: false,
            cooktime: 11,
            description: "Big coffee",
            weight: 450
        )

        let exp = expectation(description: "completion called")
        var receivedResult: Result<MenuItem, Error>?

        sut.getRealExtendentItem(item: item) { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case let .success(received) = receivedResult else {
            return XCTFail("Expected success")
        }

        XCTAssertEqual(received.id, "i1")
        XCTAssertEqual(received.name, "Latte XL")
        XCTAssertEqual(received.price, 320)
        XCTAssertEqual(received.category, item.category)
        XCTAssertEqual(received.imageURL, "https://cdn/latte-xl.png")
        XCTAssertEqual(received.available, false)
        XCTAssertEqual(received.cookingTime, 11)
        XCTAssertEqual(received.description, "Big coffee")
        XCTAssertEqual(received.weight, 450)

        XCTAssertEqual(sut.items.first?.name, "Latte XL")
        XCTAssertEqual(sut.gruppedItems[item.category.id]?.first?.weight, 450)
    }

    func test_getRealExtendentItem_whenItemIsMissing_returnsFailure() {
        let item = makeMenuItem()
        networkService.menuExtentionItemDTO = MenuExtentionItemDTO(
            id: "i1",
            name: "Latte XL",
            price: 320,
            category_id: "c1",
            category_name: "Coffee",
            image: "https://cdn/latte-xl.png",
            imagePlaseholder: "FoodMock",
            availability: true,
            cooktime: 11,
            description: nil,
            weight: nil
        )

        let exp = expectation(description: "completion called")
        var receivedResult: Result<MenuItem, Error>?

        sut.getRealExtendentItem(item: item) { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure")
        }
    }

    func test_getRealExtendentItem_whenNetworkFails_returnsFailure() {
        let item = makeMenuItem()
        sut.items = [item]
        networkService.error = MockError.sample

        let exp = expectation(description: "completion called")
        var receivedResult: Result<MenuItem, Error>?

        sut.getRealExtendentItem(item: item) { result in
            receivedResult = result
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)

        guard let receivedResult,
              case .failure = receivedResult else {
            return XCTFail("Expected failure")
        }
    }
}

// MARK: - Helpers

private extension MenuViewModelTests {
    func makeMenuItem() -> MenuItem {
        MenuItem(
            id: "i1",
            name: "Latte",
            price: 250,
            category: MenuCategory(id: "c1", name: "Coffee"),
            imageURL: "https://cdn/latte.png",
            available: true,
            toppings: [],
            cookingTime: 7
        )
    }

    func makeOrder() -> Order {
        let item = makeMenuItem()
        let address = Address(
            id: "a1",
            address: "Test address",
            coordinates: .init(latitude: 43.238949, longitude: 76.889709)
        )

        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 1

        return Order(
            id: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!,
            cart: cart,
            cutlery: 1,
            address: address,
            deliveryAdress: nil,
            comment: "test",
            timeToGetOrder: Date(),
            timeToMakeOrder: Date()
        )
    }

    func makeMenuDTO() -> MenuDTO {
        MenuDTO(
            promos: [
                PromoDTO(id: "promo-1", image: "https://cdn/promo1.png"),
                PromoDTO(id: "promo-2", image: "https://cdn/promo2.png")
            ],
            categories: [
                CategoryDTO(
                    id: "c1",
                    name: "Coffee",
                    toppings: [
                        ToppingDTO(id: "t1", name: "Milk", price: 20, imageURL: nil)
                    ]
                ),
                CategoryDTO(
                    id: "c2",
                    name: "Desserts",
                    toppings: []
                )
            ],
            items: [
                MenuItemDTO(
                    id: "i1",
                    name: "Latte",
                    image: "https://cdn/latte.png",
                    category: "c1",
                    price: 250,
                    cookTime: 7,
                    availability: true
                ),
                MenuItemDTO(
                    id: "i2",
                    name: "Espresso",
                    image: "https://cdn/espresso.png",
                    category: "c1",
                    price: 180,
                    cookTime: 5,
                    availability: true
                ),
                MenuItemDTO(
                    id: "i3",
                    name: "Cheesecake",
                    image: "https://cdn/cake.png",
                    category: "c2",
                    price: 300,
                    cookTime: 2,
                    availability: false
                )
            ]
        )
    }

    func makeMenuDTOWithUnknownCategory() -> MenuDTO {
        MenuDTO(
            promos: [],
            categories: [
                CategoryDTO(id: "c1", name: "Coffee", toppings: [])
            ],
            items: [
                MenuItemDTO(
                    id: "i1",
                    name: "Mystery Item",
                    image: "https://cdn/item.png",
                    category: "unknown-category",
                    price: 100,
                    cookTime: 3,
                    availability: true
                )
            ]
        )
    }

    func makeMenuDTOWithEmptyCategoriesAndItem() -> MenuDTO {
        MenuDTO(
            promos: [],
            categories: [],
            items: [
                MenuItemDTO(
                    id: "i1",
                    name: "Mystery Item",
                    image: "https://cdn/item.png",
                    category: "unknown-category",
                    price: 100,
                    cookTime: 3,
                    availability: true
                )
            ]
        )
    }

    func waitUntilLoaded(timeoutNanoseconds: UInt64 = 500_000_000) async {
        await waitUntil(timeoutNanoseconds: timeoutNanoseconds) {
            !self.sut.items.isEmpty
        }
    }

    func waitUntil(
        timeoutNanoseconds: UInt64 = 500_000_000,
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

private final class NetworkServiceMock: NetworkServiceProtocol {
    var menuDTO: MenuDTO?
    var menuExtentionItemDTO: MenuExtentionItemDTO?
    var error: Error?

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        if let error {
            throw error
        }

        if endpoint is MenuEndpoint, let menuDTO {
            return menuDTO as! Response
        }

        if endpoint is MenuExtentionItemEndpoint, let menuExtentionItemDTO {
            return menuExtentionItemDTO as! Response
        }

        fatalError("Unexpected endpoint: \(type(of: endpoint)), response: \(Response.self)")
    }
}
