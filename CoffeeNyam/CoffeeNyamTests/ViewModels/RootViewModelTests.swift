//
//  RootViewModelTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import XCTest
import CoreLocation
@testable import CoffeeNyam

@MainActor
final class RootViewModelTests: XCTestCase {
    func test_homeView_showsRegistrationWhenUnauthenticated() {
        let dependencies = makeSUT(isAuthenticated: false)

        XCTAssertFalse(dependencies.sut.isAuthenticated)
    }

    func test_homeView_showsMainFlowWhenAuthenticated() {
        let dependencies = makeSUT(isAuthenticated: true)

        XCTAssertTrue(dependencies.sut.isAuthenticated)
    }

    func test_logout_clearsSessionTokenCartAndNavigation() {
        let dependencies = makeSUT(isAuthenticated: true)
        let item = makeItem()
        dependencies.cartViewModel.items[item] = 2
        dependencies.coordinator.push(.profile)
        dependencies.coordinator.presentSheet(.cartDetails)

        dependencies.sut.logout()

        XCTAssertFalse(dependencies.sut.isAuthenticated)
        XCTAssertFalse(dependencies.appSessionStore.isAuthenticated)
        XCTAssertEqual(dependencies.tokenViewModel.deliteTokenCallCount, 1)
        XCTAssertTrue(dependencies.cartViewModel.items.isEmpty)
        XCTAssertTrue(dependencies.coordinator.path.isEmpty)
        XCTAssertNil(dependencies.coordinator.presentedSheet)
    }

    func test_logout_whenCurrentOrderIsActive_clearsCurrentOrderAfterDelay() async {
        let dependencies = makeSUT(isAuthenticated: true)
        let item = makeItem()
        let order = makeOrder(item: item)
        dependencies.menuViewModel.currentOrder = order

        dependencies.sut.logout()

        XCTAssertNotNil(dependencies.menuViewModel.currentOrder)

        try? await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertNil(dependencies.menuViewModel.currentOrder)
    }
}

private extension RootViewModelTests {
    struct Dependencies {
        let sut: RootViewModel
        let appSessionStore: AppSessionStoreSpy
        let tokenViewModel: TokenViewModelSpy
        let coordinator: Coordinator
        let menuViewModel: MenuViewModel
        let cartViewModel: CartViewModel
    }

    func makeSUT(isAuthenticated: Bool) -> Dependencies {
        let appSessionStore = AppSessionStoreSpy(isAuthenticated: isAuthenticated)
        let tokenViewModel = TokenViewModelSpy()
        let networkService = NetworkServiceStub()
        let paymentService = PaymentWebSocketServiceStub()
        let coordinator = Coordinator()
        let menuViewModel = MenuViewModel(networkService: networkService)
        let cartViewModel = CartViewModel(networkService: networkService, paymentService: paymentService)
        let sut = RootViewModel(
            appSessionStore: appSessionStore,
            tokenViewModel: tokenViewModel,
            coordinator: coordinator,
            cartViewModel: cartViewModel,
            menuViewModel: menuViewModel,
        )

        return Dependencies(
            sut: sut,
            appSessionStore: appSessionStore,
            tokenViewModel: tokenViewModel,
            coordinator: coordinator,
            menuViewModel: menuViewModel,
            cartViewModel: cartViewModel
        )
    }

    func makeItem() -> MenuItem {
        MenuItem(
            id: "item-1",
            name: "Latte",
            price: 250,
            category: MenuCategory(id: "coffee", name: "Coffee")
        )
    }

    func makeOrder(item: MenuItem) -> Order {
        var cart = OrderedMap<MenuItem, Int>()
        cart[item] = 1

        return Order(
            id: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!,
            cart: cart,
            cutlery: 1,
            address: Address(
                id: "address-1",
                address: "Coffee point",
                coordinates: CLLocation(latitude: 55.75, longitude: 37.62)
            ),
            deliveryAdress: nil,
            comment: nil,
            timeToGetOrder: Date(timeIntervalSince1970: 1000),
            timeToMakeOrder: Date(timeIntervalSince1970: 900)
        )
    }
}

private final class AppSessionStoreSpy: AppSessionStoreProtocol {
    var isAuthenticated: Bool

    init(isAuthenticated: Bool) {
        self.isAuthenticated = isAuthenticated
    }
}

private final class TokenViewModelSpy: TokenViewModelProtocol {
    var networkService: NetworkServiceProtocol?
    private(set) var token: String?
    private(set) var deliteTokenCallCount = 0

    func setToken(_ token: String) {
        self.token = token
    }

    func getToken() -> String? {
        token
    }

    func deliteToken() {
        deliteTokenCallCount += 1
        token = nil
    }

    func refreshToken(falture: (() -> Void)?) {}
}

private final class CurrentOrderResetSchedulerSpy {
    private var scheduledActions: [() -> Void] = []

    var scheduledActionsCount: Int {
        scheduledActions.count
    }

    func schedule(_ action: @escaping () -> Void) {
        scheduledActions.append(action)
    }

    func runScheduledActions() {
        let actions = scheduledActions
        scheduledActions.removeAll()
        actions.forEach { $0() }
    }
}

private final class NetworkServiceStub: NetworkServiceProtocol {
    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        throw CancellationError()
    }
}

private final class PaymentWebSocketServiceStub: PaymentWebSocketServiceProtocol {
    func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    ) {}
}
