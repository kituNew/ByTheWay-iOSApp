//
//  AppSessionStoreTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class AppSessionStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var sut: AppSessionStore!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "AppSessionStoreTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
        sut = AppSessionStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        sut = nil
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func test_isAuthenticated_defaultIsFalse() {
        XCTAssertFalse(sut.isAuthenticated)
    }

    func test_isAuthenticated_persistsTrue() {
        sut.isAuthenticated = true
        XCTAssertTrue(sut.isAuthenticated)
    }

    func test_isAuthenticated_persistsFalse() {
        sut.isAuthenticated = false
        XCTAssertFalse(sut.isAuthenticated)
    }
}
