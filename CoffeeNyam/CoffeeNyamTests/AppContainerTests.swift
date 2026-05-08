//
//  AppContainerTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class AppContainerTests: XCTestCase {
    private var sut: AppContainer!

    override func setUp() {
        super.setUp()
        sut = AppContainer()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_init_createsAllMainDependencies() {
        XCTAssertNotNil(sut.localStorageManager)
        XCTAssertNotNil(sut.tokenViewModel)
        XCTAssertNotNil(sut.networkService)
        XCTAssertNotNil(sut.imageService)
        XCTAssertNotNil(sut.locationService)

        XCTAssertNotNil(sut.coordinator)

        XCTAssertNotNil(sut.registrationViewModel)
        XCTAssertNotNil(sut.menuViewModel)
        XCTAssertNotNil(sut.cartViewModel)
        XCTAssertNotNil(sut.profileViewModel)
    }

    func test_init_wiresTokenViewModelToNetworkService() {
        XCTAssertNotNil(sut.tokenViewModel.networkService)

        XCTAssertTrue(
            (sut.tokenViewModel.networkService as AnyObject?) === (sut.networkService as AnyObject)
        )
    }

    func test_init_injectsSameNetworkServiceIntoAllViewModels() {
        XCTAssertTrue(
            (sut.registrationViewModel.networkService as AnyObject) === (sut.networkService as AnyObject)
        )

        XCTAssertTrue(
            (sut.menuViewModel.networkService as AnyObject) === (sut.networkService as AnyObject)
        )

        XCTAssertTrue(
            (sut.cartViewModel.networkService as AnyObject) === (sut.networkService as AnyObject)
        )

        XCTAssertTrue(
            (sut.profileViewModel.networkService as AnyObject) === (sut.networkService as AnyObject)
        )
    }

    func test_init_createsSharedCoordinator() {
        let firstReference = sut.coordinator
        let secondReference = sut.coordinator

        XCTAssertTrue(firstReference === secondReference)
    }
}
