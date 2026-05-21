//
//  ArrayFirstOrThrowTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import XCTest
@testable import CoffeeNyam

final class ArrayFirstOrThrowTests: XCTestCase {
    func test_firstOrThrow_whenArrayHasElements_returnsFirstElement() throws {
        let result = try [1, 2, 3].first(orThrow: TestError.emptyArray)

        XCTAssertEqual(result, 1)
    }

    func test_firstOrThrow_whenArrayIsEmpty_throwsProvidedError() {
        XCTAssertThrowsError(try [Int]().first(orThrow: TestError.emptyArray)) { error in
            XCTAssertEqual(error as? TestError, .emptyArray)
        }
    }
}

private enum TestError: Error, Equatable {
    case emptyArray
}
