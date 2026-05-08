//
//  CoordinatorTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class CoordinatorTests: XCTestCase {
    private var sut: Coordinator!

    override func setUp() {
        super.setUp()
        sut = Coordinator()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_push_appendsRouteToPath() {
        XCTAssertTrue(sut.path.isEmpty)

        sut.push(.profile)

        XCTAssertFalse(sut.path.isEmpty)
    }

    func test_pop_removesLastRoute() {
        sut.push(.profile)

        sut.pop()

        XCTAssertTrue(sut.path.isEmpty)
    }

    func test_pop_onEmptyPathDoesNothing() {
        XCTAssertTrue(sut.path.isEmpty)

        sut.pop()

        XCTAssertTrue(sut.path.isEmpty)
    }

    func test_popToRoot_clearsPath() {
        sut.push(.profile)
        sut.push(.historyOfOrders)

        sut.popToRoot()

        XCTAssertTrue(sut.path.isEmpty)
    }

    func test_presentSheet_setsPresentedSheet() {
        XCTAssertNil(sut.presentedSheet)

        sut.presentSheet(.cartDetails)

        XCTAssertEqual(sut.presentedSheet, .cartDetails)
    }

    func test_dismissSheet_clearsPresentedSheet() {
        sut.presentSheet(.cartDetails)

        sut.dismissSheet()

        XCTAssertNil(sut.presentedSheet)
    }
}
