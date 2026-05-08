//
//  TokenViewModelTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class TokenViewModelTests: XCTestCase {
    private var sut: TokenViewModel!
    private var networkService: NetworkServiceMock!

    override func setUp() {
        super.setUp()
        sut = TokenViewModel()
        networkService = NetworkServiceMock()

        sut.networkService = nil
        sut.deliteToken()
    }

    override func tearDown() {
        sut.deliteToken()
        sut.networkService = nil
        networkService = nil
        sut = nil
        super.tearDown()
    }

    func test_setToken_thenGetToken_returnsSavedToken() {
        sut.setToken("token_123")

        let token = sut.getToken()

        XCTAssertEqual(token, "token_123")
    }

    func test_deliteToken_removesSavedToken() {
        sut.setToken("token_123")

        sut.deliteToken()

        XCTAssertNil(sut.getToken())
    }

    func test_refreshToken_withoutNetworkService_doesNothing() async {
        sut.setToken("old_token")
        sut.networkService = nil

        sut.refreshToken()
        try? await Task.sleep(nanoseconds: 150_000_000)

        XCTAssertEqual(sut.getToken(), "old_token")
    }

    func test_refreshToken_withoutCurrentToken_doesNothing() async {
        sut.deliteToken()
        sut.networkService = networkService

        sut.refreshToken()
        try? await Task.sleep(nanoseconds: 150_000_000)

        XCTAssertEqual(networkService.refreshRequestCount, 0)
        XCTAssertNil(sut.getToken())
    }

    func test_refreshToken_withNewToken_updatesStoredToken() async {
        sut.setToken("old_token")
        sut.networkService = networkService
        networkService.refreshResponse = RefreshRespone(
            token: "new_token",
            message: nil,
            details: nil
        )

        sut.refreshToken()
        try? await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertEqual(networkService.refreshRequestCount, 1)
        XCTAssertEqual(networkService.lastRefreshRequest?.oldToken, "old_token")
        XCTAssertEqual(sut.getToken(), "new_token")
    }

    func test_refreshToken_withSameToken_keepsStoredToken() async {
        sut.setToken("same_token")
        sut.networkService = networkService
        networkService.refreshResponse = RefreshRespone(
            token: "same_token",
            message: nil,
            details: nil
        )

        sut.refreshToken()
        try? await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertEqual(networkService.refreshRequestCount, 1)
        XCTAssertEqual(networkService.lastRefreshRequest?.oldToken, "same_token")
        XCTAssertEqual(sut.getToken(), "same_token")
    }

    func test_refreshToken_whenRequestFails_keepsStoredToken() async {
        sut.setToken("old_token")
        sut.networkService = networkService
        networkService.error = MockError.sample

        sut.refreshToken()
        try? await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertEqual(networkService.refreshRequestCount, 1)
        XCTAssertEqual(networkService.lastRefreshRequest?.oldToken, "old_token")
        XCTAssertEqual(sut.getToken(), "old_token")
    }
}

// MARK: - Mocks

private enum MockError: Error {
    case sample
}

private final class NetworkServiceMock: NetworkServiceProtocol {
    var refreshResponse: RefreshRespone?
    var error: Error?

    var refreshRequestCount = 0
    var lastRefreshRequest: RefreshRequest?

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        if endpoint is RefreshEndpoint {
            refreshRequestCount += 1

            if let request = requestDTO as? RefreshRequest {
                lastRefreshRequest = request
            }

            if let error {
                throw error
            }

            guard let refreshResponse else {
                fatalError("refreshResponse was not set")
            }

            return refreshResponse as! Response
        }

        fatalError("Unexpected endpoint: \(type(of: endpoint))")
    }
}
