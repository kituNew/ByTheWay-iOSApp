//
//  ViewSnapshotTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import CoreLocation
import SwiftUI
import UIKit
import XCTest
@testable import CoffeeNyam

@MainActor
final class ViewSnapshotTests: XCTestCase {
    private let phoneSize = CGSize(width: 393, height: 852)
    private let menuGridHorizontalPadding: CGFloat = 16
    private let menuGridColumnSpacing: CGFloat = 12
    private var menuTileImageWidth: CGFloat {
        phoneSize.width * 0.38
    }
    private var menuGridColumnWidth: CGFloat {
        (phoneSize.width - menuGridHorizontalPadding * 2 - menuGridColumnSpacing) / 2
    }

    override func setUp() {
        super.setUp()
        UIView.setAnimationsEnabled(false)
    }

    override func tearDown() {
        UIView.setAnimationsEnabled(true)
        super.tearDown()
    }

    func testRegistrationViewSnapshot() {
        assertSnapshot(
            matching: RegistrationView(isAuthenticated: .constant(false))
                .environmentObject(Coordinator())
                .environmentObject(makeRegistrationViewModel()),
            named: "registration",
            size: phoneSize,
            testCase: self
        )
    }

    func testMenuItemTileSnapshot() {
        let item = makeMenuItem()
        let snapshotWidth = menuGridColumnWidth + menuGridHorizontalPadding * 2

        assertSnapshot(
            matching: MenuItemTile(
                item: item,
                onAdd: { _ in },
                addToCart: { _ in },
                itemCart: { _, _ in },
                countItems: { _ in 0 },
                imageWidth: menuTileImageWidth
            )
            .aspectRatio(1, contentMode: .fit)
            .frame(width: menuGridColumnWidth, alignment: .top)
            .padding(.horizontal, menuGridHorizontalPadding)
            .padding(.top, 16)
            .frame(width: snapshotWidth, height: 280, alignment: .top),
            named: "menu-item-tile",
            size: CGSize(width: snapshotWidth, height: 280),
            precision: 0.98,
            testCase: self
        )
    }

    func testProfileViewSnapshot() {
        assertSnapshot(
            matching: ProfileView(viewModel: makeProfileViewModel())
                .environmentObject(Coordinator()),
            named: "profile",
            size: phoneSize,
            testCase: self
        )
    }

    func testMenuDetailsSnapshot() {
        assertSnapshot(
            matching: MenuTileDetails(
                item: makeMenuItem(),
                close: {},
                addToCart: { _ in },
                possibleToppings: makeToppings(),
                toUpdate: { item, completion in completion(.success(item)) }
            ),
            named: "menu-details",
            size: phoneSize,
            precision: 0.99,
            testCase: self
        )
    }

    func testDeliveryCartDetailsSnapshot() {
        let cartViewModel = makeCartViewModel()
        var user: User? = makeUser()

        assertSnapshot(
            matching: CartDetails(
                close: {},
                toPay: {},
                toppings: { _ in self.makeToppings() },
                setOrder: { _ in },
                toUpdate: { item, completion in completion(.success(item)) },
                user: Binding(get: { user }, set: { user = $0 }),
                loadUser: {}
            )
            .environmentObject(cartViewModel),
            named: "cart-details-delivery",
            size: phoneSize,
            precision: 0.99,
            testCase: self
        )
    }

}

// MARK: - Fixtures

private extension ViewSnapshotTests {
    func makeRegistrationViewModel() -> RegistrationViewModel {
        RegistrationViewModel(
            networkService: SnapshotNetworkService(),
            tokenViewModel: SnapshotTokenViewModel()
        )
    }

    func makeProfileViewModel() -> ProfileViewModel {
        let viewModel = ProfileViewModel(networkService: SnapshotNetworkService())
        viewModel.user = makeUser()
        return viewModel
    }

    func makeCartViewModel() -> CartViewModel {
        let viewModel = CartViewModel(
            networkService: SnapshotNetworkService(),
            paymentService: SnapshotPaymentWebSocketService()
        )
        let address = makeAddress()
        viewModel.items[makeMenuItem()] = 2
        viewModel.cutlery = 2
        viewModel.addresses = [address]
        viewModel.address = address
        viewModel.mode = .delivery
        viewModel.deliveryAddress = "улица Пушкина, 10"
        viewModel.comment = "Позвонить за 5 минут"
        return viewModel
    }

    func makeMenuItem() -> MenuItem {
        MenuItem(
            id: "snapshot-plov",
            name: "Плов Узбекский",
            price: 200,
            category: makeCategory(),
            available: true,
            cookingTime: 25,
            description: "Рассыпчатый рис, морковь, специи и нежное мясо. Готовим порцию прямо перед выдачей.",
            weight: 320
        )
    }

    func makeCategory() -> MenuCategory {
        MenuCategory(
            id: "snapshot-main",
            name: "Вторые блюда",
            toppings: makeToppings()
        )
    }

    func makeToppings() -> [Topping] {
        [
            Topping(id: "snapshot-topping-1", name: "Долма", price: 100, placeholderImage: "Dolma"),
            Topping(id: "snapshot-topping-2", name: "Айчичук", price: 150, placeholderImage: "Aichichuk"),
            Topping(id: "snapshot-topping-3", name: "Лук", price: 50, placeholderImage: "Luk")
        ]
    }

    func makeAddress() -> Address {
        Address(
            id: "snapshot-address",
            address: "Красный проспект 33",
            coordinates: CLLocation(latitude: 55.030204, longitude: 82.920430)
        )
    }

    func makeUser() -> User {
        User(
            id: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!,
            name: "Владислав",
            phone: "+7 (912) 345-67-89",
            email: "hello@coffeenyam.ru",
            myAddress: "улица Пушкина, 10"
        )
    }
}

private enum SnapshotError: Error {
    case unexpectedRequest
}

private final class SnapshotNetworkService: NetworkServiceProtocol {
    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        throw SnapshotError.unexpectedRequest
    }
}

private final class SnapshotTokenViewModel: TokenViewModelProtocol {
    var networkService: NetworkServiceProtocol?
    private var token: String?

    func setToken(_ token: String) {
        self.token = token
    }

    func getToken() -> String? {
        token
    }

    func deliteToken() {
        token = nil
    }

    func refreshToken(falture: (() -> Void)?) {}
}

private final class SnapshotPaymentWebSocketService: PaymentWebSocketServiceProtocol {
    func waitPaymentResult(
        socketURL: URL,
        order: Order,
        complitionPay: @escaping (Result<Order, Error>) -> Void
    ) {
        complitionPay(.success(order))
    }
}
