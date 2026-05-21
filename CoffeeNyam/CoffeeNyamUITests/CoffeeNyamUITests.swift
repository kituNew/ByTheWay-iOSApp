//
//  CoffeeNyamUITests.swift
//  CoffeeNyamUITests
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest

@MainActor
final class CoffeeNyamUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testRegistrationFlowAuthenticatesUser() {
        launch(authenticated: false, prefilledPhoneNumber: "+7 (912) 345-67-89")

        let phoneField = app.textFields["registration.phoneTextField"]
        XCTAssertTrue(phoneField.waitForExistence(timeout: 3))

        app.buttons["registration.sendCodeButton"].tapWhenReady()

        XCTAssertTrue(app.staticTexts["Введите код"].waitForExistence(timeout: 3))
        waitBrieflyForSheetFocus()
        app.typeText("1234")

        XCTAssertTrue(app.buttons["menuItem.addButton.0"].waitForExistence(timeout: 4))
    }

    func testAuthenticatedHomeShowsMockMenuAndAddsItemToCart() {
        launch(authenticated: true)

        let addPlovButton = app.buttons["menuItem.addButton.0"]
        XCTAssertTrue(addPlovButton.waitForExistence(timeout: 3))
        addPlovButton.tap()

        let cartButton = app.buttons["cart.floatingButton"]
        XCTAssertTrue(cartButton.waitForExistence(timeout: 2))
        XCTAssertTrue(cartButton.label.contains("200"))
    }

    func testMenuDetailsAddsItemAndCartCheckoutClearsCart() {
        launch(authenticated: true)

        let plovTile = app.otherElements["menuItem.tile.0"]
        XCTAssertTrue(plovTile.waitForExistence(timeout: 3))
        plovTile.tap()

        let addToCartButton = app.buttons["menuDetails.addToCartButton"]
        XCTAssertTrue(addToCartButton.waitForExistence(timeout: 2))
        addToCartButton.tap()

        let cartButton = app.buttons["cart.floatingButton"]
        XCTAssertTrue(cartButton.waitForExistence(timeout: 2))
        XCTAssertTrue(cartButton.label.contains("200"))
        cartButton.tap()

        XCTAssertTrue(app.staticTexts["Корзина"].waitForExistence(timeout: 2))
        let payButton = app.buttons["cart.payButton"]
        let app = XCUIApplication()
        app.activate()
        XCTAssertTrue(payButton.waitForEnabled(timeout: 3))
        payButton.tap()

        XCTAssertTrue(app.buttons["menuItem.addButton.0"].waitForExistence(timeout: 4))
        XCTAssertFalse(cartButton.waitForExistence(timeout: 1))
    }

    func testProfileLogoutReturnsToRegistration() {
        launch(authenticated: true)

        app.buttons["menuItem.addButton.0"].waitForExistenceAndDiscardResult(timeout: 3)
        app.buttons["home.profileButton"].tapWhenReady()

        XCTAssertTrue(app.staticTexts["Профиль"].waitForExistence(timeout: 2))
        app.buttons["profile.logoutButton"].tapWhenReady()

        XCTAssertTrue(app.textFields["registration.phoneTextField"].waitForExistence(timeout: 2))
    }
    
    func testProfileHistoryOpensFromProfile() {
        launch(authenticated: true)
        
        app.buttons["menuItem.addButton.0"].waitForExistenceAndDiscardResult(timeout: 3)
        app.buttons["home.profileButton"].tapWhenReady()

        XCTAssertTrue(app.staticTexts["Профиль"].waitForExistence(timeout: 2))
        app.buttons["profile.historyButton"].tapWhenReady()
        XCTAssertTrue(app.staticTexts["historyProfile.mainText"].waitForExistence(timeout: 2))
    }
}

// MARK: - Helpers

private extension CoffeeNyamUITests {
    func launch(authenticated: Bool, prefilledPhoneNumber: String? = nil) {
        app = XCUIApplication()
        app.launchArguments = [
            "-coffeeNyamUITesting",
            "-isAuthenticated",
            authenticated ? "YES" : "NO"
        ]
        if let prefilledPhoneNumber {
            app.launchArguments += [
                "-prefilledPhoneNumber",
                prefilledPhoneNumber
            ]
        }
        app.launchEnvironment = [
            "COFFEENYAM_UI_TESTING": "1"
        ]
        app.launch()
    }

    func waitBrieflyForSheetFocus() {
        let expectation = expectation(description: "Sheet text field focus settles")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1)
    }
}

private extension XCUIElement {
    func tapWhenReady(timeout: TimeInterval = 3, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(waitForEnabled(timeout: timeout), "Element \(identifier) was not enabled", file: file, line: line)
        tap()
    }

    func waitForEnabled(timeout: TimeInterval) -> Bool {
        let predicate = NSPredicate(format: "exists == true AND enabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: self)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    func waitForExistenceAndDiscardResult(timeout: TimeInterval) {
        _ = waitForExistence(timeout: timeout)
    }
}
