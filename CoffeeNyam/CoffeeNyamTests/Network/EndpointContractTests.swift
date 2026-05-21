//
//  EndpointContractTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import XCTest
@testable import CoffeeNyam

final class EndpointContractTests: XCTestCase {
    func test_phoneEndpoint_usesPostAuthPhoneWithoutToken() {
        assertEndpoint(
            PhoneEndpoint(),
            path: "/auth/phone",
            method: HTTPMethod.post,
            isTokenRequired: false
        )
    }

    func test_codeEndpoint_sendsPhoneAndCodeAsQuery() {
        let endpoint = CodeEndpoint(phone: "+7 (777) 123-45-67", code: "1234")

        assertEndpoint(
            endpoint,
            path: "/auth/verefy",
            method: HTTPMethod.get,
            isTokenRequired: false,
            queryParameters: [
                "phone": "+7 (777) 123-45-67",
                "code": "1234"
            ]
        )
    }

    func test_refreshEndpoint_usesPostAuthRefreshWithoutToken() {
        assertEndpoint(
            RefreshEndpoint(),
            path: "/auth/refresh",
            method: HTTPMethod.post,
            isTokenRequired: false
        )
    }

    func test_menuEndpoint_replacesBrandId() {
        assertEndpoint(
            MenuEndpoint(),
            path: "/brands/\(APIRoutes.brandID)/menu",
            method: HTTPMethod.get,
            isTokenRequired: false
        )
    }

    func test_menuExtensionEndpoint_replacesBrandIdAndItemId() {
        assertEndpoint(
            MenuExtentionItemEndpoint(itemId: "item-123"),
            path: "/brands/\(APIRoutes.brandID)/items/item-123",
            method: HTTPMethod.get,
            isTokenRequired: false
        )
    }

    func test_addressEndpoint_requiresToken() {
        assertEndpoint(
            AddressEndpoint(),
            path: "/brands/\(APIRoutes.brandID)/restaurants",
            method: HTTPMethod.get,
            isTokenRequired: true
        )
    }

    func test_orderEndpoint_usesPostOrdersAndRequiresToken() {
        assertEndpoint(
            OrderEndpoint(),
            path: "/orders",
            method: HTTPMethod.post,
            isTokenRequired: true
        )
    }

    func test_userEndpoint_usesGetProfileAndRequiresToken() {
        assertEndpoint(
            UserEndpoint(),
            path: "/profile",
            method: HTTPMethod.get,
            isTokenRequired: true
        )
    }

    func test_userPatchEndpoint_usesPatchProfileAndRequiresToken() {
        assertEndpoint(
            UserPatchEndpoint(),
            path: "/profile",
            method: HTTPMethod.patch,
            isTokenRequired: true
        )
    }

    func test_userDeleteEndpoint_usesDeleteProfileAndRequiresToken() {
        assertEndpoint(
            UserDeleteEndpoint(),
            path: "/profile",
            method: HTTPMethod.delete,
            isTokenRequired: true
        )
    }

    private func assertEndpoint(
        _ endpoint: Endpoint,
        path: String,
        method: String,
        isTokenRequired: Bool,
        queryParameters: [String: String]? = nil,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(endpoint.baseURL, APIRoutes().baseURL)
        XCTAssertEqual(endpoint.path, path, file: file, line: line)
        XCTAssertEqual(endpoint.method, method, file: file, line: line)
        XCTAssertEqual(endpoint.isTokenRequired, isTokenRequired, file: file, line: line)
        XCTAssertEqual(endpoint.queryParameters, queryParameters, file: file, line: line)
        XCTAssertNil(endpoint.headers, file: file, line: line)
        XCTAssertNil(endpoint.loginString, file: file, line: line)
    }
}
