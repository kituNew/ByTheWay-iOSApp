//
//  RegistrationViewModelTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class RegistrationViewModelTests: XCTestCase {
    private var sut: RegistrationViewModel!
    private var networkService: NetworkServiceMock!
    private var tokenViewModel: TokenViewModelMock!

    override func setUp() {
        super.setUp()
        networkService = NetworkServiceMock()
        tokenViewModel = TokenViewModelMock()
        sut = RegistrationViewModel(
            networkService: networkService,
            tokenViewModel: tokenViewModel
        )
    }

    override func tearDown() {
        sut = nil
        networkService = nil
        tokenViewModel = nil
        super.tearDown()
    }

    func test_isNumberValid_returnsTrueForCorrectPhone() {
        XCTAssertTrue(sut.isNumberValid("+7 (777) 123-45-67"))
    }

    func test_isNumberValid_returnsFalseForInvalidPhone() {
        XCTAssertFalse(sut.isNumberValid("7771234567"))
        XCTAssertFalse(sut.isNumberValid("+7 (77) 123-45-67"))
        XCTAssertFalse(sut.isNumberValid("+7 (777) 123-45"))
    }

    func test_formatPhoneNumber_emptyInput_returnsEmptyString() {
        XCTAssertEqual(sut.formatPhoneNumber(""), "")
    }

    func test_formatPhoneNumber_twoSymbolsInput_returnsEmptyString() {
        XCTAssertEqual(sut.formatPhoneNumber("+7"), "")
    }

    func test_formatPhoneNumber_removesLeading7() {
        let result = sut.formatPhoneNumber("71234567890")
        XCTAssertEqual(result, "+7 (123) 456-78-90")
    }

    func test_formatPhoneNumber_removesLeading8() {
        let result = sut.formatPhoneNumber("81234567890")
        XCTAssertEqual(result, "+7 (123) 456-78-90")
    }

    func test_formatPhoneNumber_truncatesToTenDigits() {
        let result = sut.formatPhoneNumber("812345678901234")
        XCTAssertEqual(result, "+7 (123) 456-78-90")
    }

    func test_formatPhoneNumber_formatsCompleteNumberCorrectly() {
        let result = sut.formatPhoneNumber("+7 (777) 1234567")
        XCTAssertEqual(result, "+7 (777) 123-45-67")
    }

    func test_formatPhoneNumber_formatsPartialNumberCorrectly() {
        let result = sut.formatPhoneNumber("87771")
        XCTAssertEqual(result, "+7 (777) 1")
    }

    func test_formatCode_whenLengthLessThanOrEqualToFour_returnsSameString() {
        XCTAssertEqual(sut.formatCode("1234"), "1234")
        XCTAssertEqual(sut.formatCode("12"), "12")
    }

    func test_formatCode_whenLengthGreaterThanFour_returnsSameString() {
        XCTAssertEqual(sut.formatCode("123456"), "123456")
    }

    func test_sendUser_returnsTrueWhenBackendMessageIsSmsCodeSent() {
        networkService.phoneResponse = PhoneRespone(message: "SMS code sent", details: nil)
        let exp = expectation(description: "completion called")

        var result: Bool?

        sut.sendUser(phone: "+7 (777) 123-45-67") { success in
            result = success
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)
        XCTAssertEqual(result, true)
    }

    func test_sendUser_returnsFalseForUnexpectedBackendMessage() {
        networkService.phoneResponse = PhoneRespone(message: "Something else", details: nil)
        let exp = expectation(description: "completion called")

        var result: Bool?

        sut.sendUser(phone: "+7 (777) 123-45-67") { success in
            result = success
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)
        XCTAssertEqual(result, false)
    }

    func test_sendUser_returnsFalseOnRequestError() {
        networkService.error = MockError.sample
        let exp = expectation(description: "completion called")

        var result: Bool?

        sut.sendUser(phone: "+7 (777) 123-45-67") { success in
            result = success
            exp.fulfill()
        }

        wait(for: [exp], timeout: 1.0)
        XCTAssertEqual(result, false)
    }

    func test_checkCode_validResponse_savesTokenAndCallsValidClosure() {
        networkService.codeResponse = CodeRespone(valide: true, token: "token_123", message: nil, details: nil)

        let validExp = expectation(description: "valid closure called")
        let invalidExp = expectation(description: "invalid closure not called")
        invalidExp.isInverted = true

        sut.checkCode(
            phoneNumber: "+7 (777) 123-45-67",
            code: "1234",
            ifInvalideCode: {
                invalidExp.fulfill()
            },
            ifValideCode: {
                validExp.fulfill()
            }
        )

        wait(for: [validExp, invalidExp], timeout: 1.0)
        XCTAssertEqual(tokenViewModel.savedToken, "token_123")
    }

    func test_checkCode_invalidResponse_callsInvalidClosure() {
        networkService.codeResponse = CodeRespone(valide: false, token: "token_123", message: nil, details: nil)

        let validExp = expectation(description: "valid closure not called")
        validExp.isInverted = true

        let invalidExp = expectation(description: "invalid closure called")

        sut.checkCode(
            phoneNumber: "+7 (777) 123-45-67",
            code: "1234",
            ifInvalideCode: {
                invalidExp.fulfill()
            },
            ifValideCode: {
                validExp.fulfill()
            }
        )

        wait(for: [invalidExp, validExp], timeout: 1.0)
        XCTAssertNil(tokenViewModel.savedToken)
    }

    func test_checkCode_validWithoutToken_callsInvalidClosure() {
        networkService.codeResponse = CodeRespone(valide: true, token: nil, message: nil, details: nil)

        let validExp = expectation(description: "valid closure not called")
        validExp.isInverted = true

        let invalidExp = expectation(description: "invalid closure called")

        sut.checkCode(
            phoneNumber: "+7 (777) 123-45-67",
            code: "1234",
            ifInvalideCode: {
                invalidExp.fulfill()
            },
            ifValideCode: {
                validExp.fulfill()
            }
        )

        wait(for: [invalidExp, validExp], timeout: 1.0)
        XCTAssertNil(tokenViewModel.savedToken)
    }

    func test_checkCode_requestError_callsInvalidClosure() {
        networkService.error = MockError.sample

        let validExp = expectation(description: "valid closure not called")
        validExp.isInverted = true

        let invalidExp = expectation(description: "invalid closure called")

        sut.checkCode(
            phoneNumber: "+7 (777) 123-45-67",
            code: "1234",
            ifInvalideCode: {
                invalidExp.fulfill()
            },
            ifValideCode: {
                validExp.fulfill()
            }
        )

        wait(for: [invalidExp, validExp], timeout: 1.0)
        XCTAssertNil(tokenViewModel.savedToken)
    }

    func test_mockCheckCode_callsValidClosure() {
        let validExp = expectation(description: "valid closure called")
        let invalidExp = expectation(description: "invalid closure not called")
        invalidExp.isInverted = true

        sut.mockCheckCode(
            phoneNumber: "+7 (777) 123-45-67",
            code: "1234",
            ifInvalideCode: {
                invalidExp.fulfill()
            },
            ifValideCode: {
                validExp.fulfill()
            }
        )

        wait(for: [validExp, invalidExp], timeout: 1.0)
    }
}

// MARK: - Mocks

private enum MockError: Error {
    case sample
}

private final class NetworkServiceMock: NetworkServiceProtocol {
    var phoneResponse: PhoneRespone?
    var codeResponse: CodeRespone?
    var error: Error?

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        if let error {
            throw error
        }

        if Response.self == PhoneRespone.self, let phoneResponse {
            return phoneResponse as! Response
        }

        if Response.self == CodeRespone.self, let codeResponse {
            return codeResponse as! Response
        }

        fatalError("Unexpected response type: \(Response.self)")
    }
}

private final class TokenViewModelMock: TokenViewModelProtocol {
    var networkService: NetworkServiceProtocol?
    var savedToken: String?

    func setToken(_ token: String) {
        savedToken = token
    }

    func getToken() -> String? {
        savedToken
    }

    func deliteToken() {
        savedToken = nil
    }

    func refreshToken(falture: (() -> Void)?) { }
}
