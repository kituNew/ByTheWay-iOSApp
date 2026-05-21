//
//  CoffeeNyamUITestsLaunchTests.swift
//  CoffeeNyamUITests
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest

final class CoffeeNyamUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        false
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launchArguments = [
            "-coffeeNyamUITesting",
            "-isAuthenticated",
            "YES"
        ]
        app.launchEnvironment = [
            "COFFEENYAM_UI_TESTING": "1"
        ]
        app.launch()

        XCTAssertTrue(app.buttons["menuItem.addButton.0"].waitForExistence(timeout: 3))

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
