//
//  KeychainStoreTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class KeychainStoreTests: XCTestCase {
    private var sut: KeychainStore!
    private var service: String!

    override func setUp() {
        super.setUp()

        service = "KeychainStoreTests.\(UUID().uuidString)"
        sut = KeychainStore(service: service)
    }

    override func tearDown() {
        try? sut.delete(for: "accessToken")
        try? sut.delete(for: "refreshToken")
        sut = nil
        service = nil
        super.tearDown()
    }

    func test_saveThenRead_returnsSavedValue() throws {
        try sut.save("token_123", for: "accessToken")

        let value = try sut.read(for: "accessToken")

        XCTAssertEqual(value, "token_123")
    }

    func test_save_existingAccount_updatesValue() throws {
        try sut.save("old_token", for: "accessToken")
        try sut.save("new_token", for: "accessToken")

        let value = try sut.read(for: "accessToken")

        XCTAssertEqual(value, "new_token")
    }

    func test_delete_removesValue() throws {
        try sut.save("token_123", for: "accessToken")

        try sut.delete(for: "accessToken")

        let value = try sut.read(for: "accessToken")

        XCTAssertNil(value)
    }

    func test_read_missingAccount_returnsNil() throws {
        let value = try sut.read(for: "missing_account")

        XCTAssertNil(value)
    }

    func test_delete_missingAccount_doesNotThrow() {
        XCTAssertNoThrow(try sut.delete(for: "missing_account"))
    }

    func test_valuesForDifferentAccounts_doNotConflict() throws {
        try sut.save("access_1", for: "accessToken")
        try sut.save("refresh_1", for: "refreshToken")

        let access = try sut.read(for: "accessToken")
        let refresh = try sut.read(for: "refreshToken")

        XCTAssertEqual(access, "access_1")
        XCTAssertEqual(refresh, "refresh_1")
    }
}
