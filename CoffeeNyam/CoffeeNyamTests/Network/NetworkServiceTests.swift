//
//  NetworkServiceTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class NetworkServiceTests: XCTestCase {
    private var sut: NetworkService!
    private var tokenViewModel: TokenViewModelMock!
    private var session: URLSession!

    override func setUp() {
        super.setUp()

        URLProtocolMock.reset()

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolMock.self]
        session = URLSession(configuration: configuration)

        tokenViewModel = TokenViewModelMock()
        sut = NetworkService(session: session, tokenViewModel: tokenViewModel)
    }

    override func tearDown() {
        URLProtocolMock.reset()
        sut = nil
        tokenViewModel = nil
        session = nil
        super.tearDown()
    }

    func test_request_get_buildsCorrectURLWithPathAndQuery_andDoesNotAttachBody() async throws {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/menu",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: ["page": "2", "limit": "20"],
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = try JSONEncoder().encode(TestResponse(value: "ok"))
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/menu?page=2&limit=20")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let _: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: EmptyRequest()
        )

        let request = try XCTUnwrap(URLProtocolMock.lastRequest)
        let url = try XCTUnwrap(request.url)
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let queryItems = Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") })

        XCTAssertEqual(request.httpMethod, HTTPMethod.get)
        XCTAssertEqual(components.scheme, "https")
        XCTAssertEqual(components.host, "example.com")
        XCTAssertEqual(components.path, "/menu")
        XCTAssertEqual(queryItems["page"], "2")
        XCTAssertEqual(queryItems["limit"], "20")
        XCTAssertNil(request.httpBody)
    }

    func test_request_nonGet_encodesJSONBody_andSetsContentType() async throws {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/auth",
            method: HTTPMethod.post,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        let dto = TestRequest(name: "Vlad", count: 3)

        URLProtocolMock.responseData = try JSONEncoder().encode(TestResponse(value: "ok"))
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/auth")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let _: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: dto
        )

        let request = try XCTUnwrap(URLProtocolMock.lastRequest)
        let body = try XCTUnwrap(URLProtocolMock.lastBodyData)
        let decoded = try JSONDecoder().decode(TestRequest.self, from: body)

        XCTAssertEqual(request.httpMethod, HTTPMethod.post)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertEqual(decoded, dto)
    }

    func test_request_appliesCustomHeaders() async throws {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/profile",
            method: HTTPMethod.get,
            headers: [
                "X-App-Version": "1.0",
                "X-Platform": "iOS"
            ],
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = try JSONEncoder().encode(TestResponse(value: "ok"))
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/profile")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let _: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: EmptyRequest()
        )

        let request = try XCTUnwrap(URLProtocolMock.lastRequest)
        XCTAssertEqual(request.value(forHTTPHeaderField: "X-App-Version"), "1.0")
        XCTAssertEqual(request.value(forHTTPHeaderField: "X-Platform"), "iOS")
    }

    func test_request_tokenRequired_addsAuthorizationHeader() async throws {
        tokenViewModel.token = "abc123"

        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/secure",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: true
        )

        URLProtocolMock.responseData = try JSONEncoder().encode(TestResponse(value: "ok"))
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/secure")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let _: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: EmptyRequest()
        )

        let request = try XCTUnwrap(URLProtocolMock.lastRequest)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer abc123")
    }

    func test_request_tokenNotRequired_doesNotAddAuthorizationHeader() async throws {
        tokenViewModel.token = "abc123"

        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/public",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = try JSONEncoder().encode(TestResponse(value: "ok"))
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/public")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let _: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: EmptyRequest()
        )

        let request = try XCTUnwrap(URLProtocolMock.lastRequest)
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
    }

    func test_request_nilBaseURL_throwsInternalError() async {
        let endpoint = EndpointStub(
            baseURL: nil,
            path: "/broken",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        do {
            let _: TestResponse = try await sut.request(
                endpoint: endpoint,
                requestDTO: EmptyRequest()
            )
            XCTFail("Expected error to be thrown")
        } catch let error as NetworkError {
            guard case .internalError = error else {
                return XCTFail("Expected internalError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_nonHTTPResponse_throwsUnknownError() async {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/test",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = Data()
        URLProtocolMock.response = URLResponse(
            url: URL(string: "https://example.com/test")!,
            mimeType: nil,
            expectedContentLength: 0,
            textEncodingName: nil
        )

        do {
            let _: TestResponse = try await sut.request(
                endpoint: endpoint,
                requestDTO: EmptyRequest()
            )
            XCTFail("Expected error to be thrown")
        } catch let error as NetworkError {
            guard case .unknownError = error else {
                return XCTFail("Expected unknownError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_invalidStatusCode_throwsInvalidServerResponseCode() async {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/test",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = Data()
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/test")!,
            statusCode: 401,
            httpVersion: nil,
            headerFields: nil
        )

        do {
            let _: TestResponse = try await sut.request(
                endpoint: endpoint,
                requestDTO: EmptyRequest()
            )
            XCTFail("Expected error to be thrown")
        } catch let error as NetworkError {
            guard case .invalidServerResponseCode(let code) = error else {
                return XCTFail("Expected invalidServerResponseCode, got \(error)")
            }
            XCTAssertEqual(code, 401)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_request_validResponse_decodesResponse() async throws {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/decode",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        let expected = TestResponse(value: "hello")
        URLProtocolMock.responseData = try JSONEncoder().encode(expected)
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/decode")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let response: TestResponse = try await sut.request(
            endpoint: endpoint,
            requestDTO: EmptyRequest()
        )

        XCTAssertEqual(response, expected)
    }

    func test_request_invalidJSON_throwsDecodingError() async {
        let endpoint = EndpointStub(
            baseURL: URL(string: "https://example.com")!,
            path: "/decode",
            method: HTTPMethod.get,
            headers: nil,
            queryParameters: nil,
            loginString: nil,
            isTokenRequired: false
        )

        URLProtocolMock.responseData = Data("not json".utf8)
        URLProtocolMock.response = HTTPURLResponse(
            url: URL(string: "https://example.com/decode")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        do {
            let _: TestResponse = try await sut.request(
                endpoint: endpoint,
                requestDTO: EmptyRequest()
            )
            XCTFail("Expected decoding error")
        } catch is DecodingError {
            XCTAssertTrue(true)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}

// MARK: - Helpers

private struct EmptyRequest: Encodable {}

private struct TestRequest: Codable, Equatable {
    let name: String
    let count: Int
}

private struct TestResponse: Codable, Equatable {
    let value: String
}

private struct EndpointStub: Endpoint {
    let baseURL: URL?
    let path: String
    let method: String
    let headers: [String: String]?
    let queryParameters: [String: String]?
    let loginString: String?
    let isTokenRequired: Bool
}

private final class TokenViewModelMock: TokenViewModelProtocol {
    weak var networkService: NetworkServiceProtocol?
    var token: String?
    var shouldFailRefresh = false
    private(set) var refreshTokenCalled = false

    func setToken(_ token: String) {
        self.token = token
    }

    func getToken() -> String? {
        token
    }

    func deliteToken() {
        token = nil
    }

    func refreshToken(falture: (() -> Void)?) {}
}

private final class URLProtocolMock: URLProtocol {
    static var lastRequest: URLRequest?
    static var lastBodyData: Data?
    static var response: URLResponse?
    static var responseData: Data?
    static var error: Error?

    static func reset() {
        lastRequest = nil
        lastBodyData = nil
        response = nil
        responseData = nil
        error = nil
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        URLProtocolMock.lastRequest = request
        URLProtocolMock.lastBodyData = request.httpBody ?? readBody(from: request)

        if let error = URLProtocolMock.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let response = URLProtocolMock.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        if let data = URLProtocolMock.responseData {
            client?.urlProtocol(self, didLoad: data)
        }

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private func readBody(from request: URLRequest) -> Data? {
        guard let stream = request.httpBodyStream else { return nil }

        stream.open()
        defer { stream.close() }

        let bufferSize = 1024
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }

        var data = Data()

        while stream.hasBytesAvailable {
            let read = stream.read(buffer, maxLength: bufferSize)
            if read < 0 {
                return nil
            }
            if read == 0 {
                break
            }
            data.append(buffer, count: read)
        }

        return data
    }
}
