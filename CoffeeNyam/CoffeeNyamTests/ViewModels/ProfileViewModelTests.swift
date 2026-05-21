//
//  ProfileViewModelTests.swift
//  CoffeeNyamTests
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

@MainActor
final class ProfileViewModelTests: XCTestCase {
    private var sut: ProfileViewModel!
    private var networkService: NetworkServiceSpy!

    override func setUp() {
        super.setUp()
        networkService = NetworkServiceSpy()
        sut = ProfileViewModel(networkService: networkService)
    }

    override func tearDown() {
        sut = nil
        networkService = nil
        super.tearDown()
    }

    func test_saveUser_updatesLocalUser() {
        sut.user = makeUser()
        networkService.userPatchResponse = UserDTO(user: makeUser())

        sut.saveUser(
            name: "Vlad",
            phone: "7771234567",
            email: "vlad@test.com",
            address: "Almaty"
        )

        XCTAssertEqual(sut.user?.name, "Vlad")
        XCTAssertEqual(sut.user?.phone, "7771234567")
        XCTAssertEqual(sut.user?.email, "vlad@test.com")
        XCTAssertEqual(sut.user?.myAddress, "Almaty")
    }

    func test_saveUser_withEmptyAddress_doesNotOverwriteExistingAddress() {
        var user = makeUser()
        user.myAddress = "Old address"
        sut.user = user
        networkService.userPatchResponse = UserDTO(user: makeUser())

        sut.saveUser(
            name: "New Name",
            phone: "7000000000",
            email: "new@test.com",
            address: ""
        )

        XCTAssertEqual(sut.user?.name, "New Name")
        XCTAssertEqual(sut.user?.phone, "7000000000")
        XCTAssertEqual(sut.user?.email, "new@test.com")
        XCTAssertEqual(sut.user?.myAddress, "Old address")
    }

    func test_saveUser_whenUserIsNil_doesNothingAndDoesNotCallNetwork() async {
        sut.user = nil

        sut.saveUser(
            name: "Vlad",
            phone: "7771234567",
            email: "vlad@test.com",
            address: "Almaty"
        )

        try? await Task.sleep(nanoseconds: 100_000_000)

        XCTAssertNil(sut.user)
        XCTAssertEqual(networkService.userPatchRequestCount, 0)
    }

    func test_saveUser_callsRemoteSave() async {
        sut.user = makeUser()
        networkService.userPatchResponse = UserDTO(user: makeUser())

        sut.saveUser(
            name: "Vlad",
            phone: "7771234567",
            email: "vlad@test.com",
            address: "Almaty"
        )

        try? await Task.sleep(nanoseconds: 100_000_000)

        XCTAssertEqual(networkService.userPatchRequestCount, 1)
    }

    func test_deliteUser_setsUserToNil() {
        sut.user = makeUser()

        sut.deliteUser()

        XCTAssertNil(sut.user)
    }

    func test_deliteAccount_callsLogoutOnSuccess() async {
        let exp = expectation(description: "logout called")
        networkService.userDeleteResponse = UserDeleteResponse()

        sut.logout = {
            exp.fulfill()
        }

        sut.deliteAccount()

        await fulfillment(of: [exp], timeout: 1.0)
        XCTAssertEqual(networkService.userDeleteRequestCount, 1)
    }

    func test_deliteAccount_callsLogoutOnFailure() async {
        let exp = expectation(description: "logout called")
        networkService.error = MockError.sample

        sut.logout = {
            exp.fulfill()
        }

        sut.deliteAccount()

        await fulfillment(of: [exp], timeout: 1.0)
        XCTAssertEqual(networkService.userDeleteRequestCount, 1)
    }

    func test_loadMockUser_usesDefaultPhone() async {
        sut.user = nil

        sut.loadMockUser()

        try? await Task.sleep(nanoseconds: 120_000_000)

        XCTAssertNotNil(sut.user)
        XCTAssertEqual(sut.user?.phone, "71231231212")
    }

    func test_loadMockUser_usesInjectedMockPhone() async {
        sut.user = nil
        sut.setMockPhone("79998887766")

        sut.loadMockUser()

        try? await Task.sleep(nanoseconds: 120_000_000)

        XCTAssertEqual(sut.user?.phone, "79998887766")
    }

    func test_loadUser_success_setsMappedUser() async {
        let dtoUser = makeUser()
        networkService.userResponse = UserDTO(user: dtoUser)

        sut.loadUser()

        try? await Task.sleep(nanoseconds: 120_000_000)

        XCTAssertNotNil(sut.user)
        XCTAssertEqual(sut.user?.id, dtoUser.id)
        XCTAssertEqual(sut.user?.phone, dtoUser.phone)
        XCTAssertEqual(sut.user?.email, dtoUser.email)
        XCTAssertEqual(sut.user?.name, dtoUser.name)
        XCTAssertEqual(sut.user?.myAddress, dtoUser.myAddress)
        XCTAssertEqual(networkService.userRequestCount, 1)
    }

    func test_loadUser_failure_callsLogoutAndKeepsUserUnchanged() async {
        let exp = expectation(description: "logout called")
        let existingUser = makeUser()
        sut.user = existingUser
        sut.logout = {
            exp.fulfill()
        }
        networkService.error = MockError.sample

        sut.loadUser()

        await fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(sut.user?.id, existingUser.id)
        XCTAssertEqual(networkService.userRequestCount, 1)
    }
}

// MARK: - Helpers

private extension ProfileViewModelTests {
    func makeUser() -> User {
        var user = User(
            id: UUID(uuidString: "12345678-1234-1234-1234-123456789ABC")!,
            phone: "71234567890",
            email: "old@test.com"
        )
        user.name = "Old Name"
        user.myAddress = "Old City"
        return user
    }
}

private enum MockError: Error {
    case sample
}

private final class NetworkServiceSpy: NetworkServiceProtocol {
    var error: Error?

    var userPatchRequestCount = 0
    var userDeleteRequestCount = 0
    var userRequestCount = 0

    var userPatchResponse: UserDTO?
    var userDeleteResponse: UserDeleteResponse?
    var userResponse: UserDTO?

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        if endpoint is UserPatchEndpoint {
            userPatchRequestCount += 1
            if let error { throw error }
            guard let userPatchResponse else {
                fatalError("userPatchResponse was not set")
            }
            return userPatchResponse as! Response
        }

        if endpoint is UserDeleteEndpoint {
            userDeleteRequestCount += 1
            if let error { throw error }
            guard let userDeleteResponse else {
                fatalError("userDeleteResponse was not set")
            }
            return userDeleteResponse as! Response
        }

        if endpoint is UserEndpoint {
            userRequestCount += 1
            if let error { throw error }
            guard let userResponse else {
                fatalError("userResponse was not set")
            }
            return userResponse as! Response
        }

        fatalError("Unexpected endpoint: \(type(of: endpoint))")
    }
}
