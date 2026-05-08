//
//  LocalStorageManagerTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class LocalStorageManagerTests: XCTestCase {
    private var sut: LocalStorageManager!

    override func setUp() {
        super.setUp()
        sut = LocalStorageManager()
    }

    override func tearDown() {
        try? sut.clear(storageType: .documents)
        try? sut.clear(storageType: .caches)
        sut = nil
        super.tearDown()
    }

    func test_saveAndFetch_roundTripsCodableValue_inDocuments() throws {
        let key = uniqueKey("user")
        let value = TestCodable(id: 1, name: "Vlad")

        try sut.save(value, forKey: key, storageType: .documents)
        let fetched: TestCodable? = try sut.fetch(forKey: key, storageType: .documents)

        XCTAssertEqual(fetched, value)
    }

    func test_saveAndFetch_roundTripsCodableValue_inCaches() throws {
        let key = uniqueKey("user")
        let value = TestCodable(id: 2, name: "Coffee")

        try sut.save(value, forKey: key, storageType: .caches)
        let fetched: TestCodable? = try sut.fetch(forKey: key, storageType: .caches)

        XCTAssertEqual(fetched, value)
    }

    func test_fetch_missingKeyReturnsNil() throws {
        let key = uniqueKey("missing")

        let fetched: TestCodable? = try sut.fetch(forKey: key, storageType: .documents)

        XCTAssertNil(fetched)
    }

    func test_remove_deletesSavedValue() throws {
        let key = uniqueKey("user")
        let value = TestCodable(id: 3, name: "Delete me")

        try sut.save(value, forKey: key, storageType: .documents)
        try sut.remove(forKey: key, storageType: .documents)

        let fetched: TestCodable? = try sut.fetch(forKey: key, storageType: .documents)

        XCTAssertNil(fetched)
    }

    func test_clear_removesAllFilesInSelectedStorage() throws {
        let key1 = uniqueKey("first")
        let key2 = uniqueKey("second")

        try sut.save(TestCodable(id: 1, name: "A"), forKey: key1, storageType: .caches)
        try sut.save(TestCodable(id: 2, name: "B"), forKey: key2, storageType: .caches)

        try sut.clear(storageType: .caches)

        let fetched1: TestCodable? = try sut.fetch(forKey: key1, storageType: .caches)
        let fetched2: TestCodable? = try sut.fetch(forKey: key2, storageType: .caches)

        XCTAssertNil(fetched1)
        XCTAssertNil(fetched2)
    }

    func test_sameKey_inDifferentStorageTypesDoesNotConflict() throws {
        let key = uniqueKey("shared")
        let documentsValue = TestCodable(id: 10, name: "Documents")
        let cachesValue = TestCodable(id: 20, name: "Caches")

        try sut.save(documentsValue, forKey: key, storageType: .documents)
        try sut.save(cachesValue, forKey: key, storageType: .caches)

        let fetchedFromDocuments: TestCodable? = try sut.fetch(forKey: key, storageType: .documents)
        let fetchedFromCaches: TestCodable? = try sut.fetch(forKey: key, storageType: .caches)

        XCTAssertEqual(fetchedFromDocuments, documentsValue)
        XCTAssertEqual(fetchedFromCaches, cachesValue)
    }

    func test_remove_missingKey_doesNotThrow() throws {
        let key = uniqueKey("missing-remove")

        XCTAssertNoThrow(try sut.remove(forKey: key, storageType: .documents))
    }

    func test_clear_emptyStorage_doesNotThrow() throws {
        XCTAssertNoThrow(try sut.clear(storageType: .documents))
        XCTAssertNoThrow(try sut.clear(storageType: .caches))
    }
}

// MARK: - Helpers

private extension LocalStorageManagerTests {
    struct TestCodable: Codable, Equatable {
        let id: Int
        let name: String
    }

    func uniqueKey(_ prefix: String) -> String {
        "\(prefix)-\(UUID().uuidString).json"
    }
}
