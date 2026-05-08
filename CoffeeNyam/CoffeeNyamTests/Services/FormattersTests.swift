//
//  FormattersTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class FormattersTests: XCTestCase {
    func test_phoneFormatter_formatsCompleteNumberCorrectly() {
        let sut = PhoneFormatter()

        let result = sut.format("87771234567")

        XCTAssertEqual(result, "+7 (777) 123-45-67")
    }

    func test_phoneFormatter_truncatesExtraDigits() {
        let sut = PhoneFormatter()

        let result = sut.format("877712345678999")

        XCTAssertEqual(result, "+7 (777) 123-45-67")
    }

    func test_phoneValidator_returnsTrueForValidPhone() {
        let sut = PhoneValidator()

        let result = sut.isValid("+7 (777) 123-45-67")

        XCTAssertTrue(result)
    }

    func test_codeFormatter_returnsSameCodeWhenLengthIsGreaterThanFour() {
        let sut = CodeFormatter()

        let result = sut.format("123456")

        XCTAssertEqual(result, "123456")
    }
}
