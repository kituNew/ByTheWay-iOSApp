//
//  ImageServiceTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
import SwiftUI
import CryptoKit
@testable import CoffeeNyam

final class ImageServiceTests: XCTestCase {
    private var sut: ImageService!
    private var localStorage: LocalStorageSpy!
    private var session: URLSession!

    override func setUp() {
        super.setUp()

        URLProtocolDownloadMock.reset()

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolDownloadMock.self]
        session = URLSession(configuration: configuration)

        localStorage = LocalStorageSpy()
        sut = ImageService(session: session, localStorageManager: localStorage)
    }

    override func tearDown() {
        URLProtocolDownloadMock.reset()
        sut = nil
        localStorage = nil
        session = nil
        super.tearDown()
    }

    func test_fetchImageFromCache_missingImage_returnsNil() throws {
        let url = URL(string: "https://example.com/image.png")!

        let image = try sut.fetchImageFromCache(url: url)

        XCTAssertNil(image)
    }
    
    func test_saveImageToCache_thenFetch_returnsImage() throws {
        let url = URL(string: "https://example.com/image.png")!
        let image = makeImage()
        let key = cacheKey(for: url)
        let expectedData = try XCTUnwrap(image.pngData())

        try sut.saveImageToCache(uiImage: image, url: url)
        let storedData: Data? = try localStorage.fetch(forKey: key, storageType: .caches)
        let fetched = try sut.fetchImageFromCache(url: url)

        XCTAssertEqual(storedData, expectedData)
        XCTAssertNotNil(fetched)
        XCTAssertEqual(fetched?.cgImage?.width, image.cgImage?.width)
        XCTAssertEqual(fetched?.cgImage?.height, image.cgImage?.height)
    }

    func test_downloadImage_whenImageExistsInCache_returnsCachedImageAndDoesNotCallNetwork() async throws {
        let url = URL(string: "https://example.com/cached.png")!
        let image = makeImage()

        try sut.saveImageToCache(uiImage: image, url: url)

        let downloaded = try await sut.downloadImage(from: url)

        XCTAssertEqual(downloaded.cgImage?.width, image.cgImage?.width)
        XCTAssertEqual(downloaded.cgImage?.height, image.cgImage?.height)
        XCTAssertEqual(URLProtocolDownloadMock.requestCount, 0)
    }

    func test_downloadImage_successfullyDownloadsAndCachesImage() async throws {
        let url = URL(string: "https://example.com/remote.png")!
        let image = makeImage()
        let imageData = try XCTUnwrap(image.pngData())
        let key = cacheKey(for: url)

        URLProtocolDownloadMock.responseData = imageData
        URLProtocolDownloadMock.response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let downloaded = try await sut.downloadImage(from: url)
        let cached = try sut.fetchImageFromCache(url: url)
        let storedData: Data? = try localStorage.fetch(forKey: key, storageType: .caches)

        XCTAssertEqual(URLProtocolDownloadMock.requestCount, 1)

        XCTAssertEqual(downloaded.cgImage?.width, image.cgImage?.width)
        XCTAssertEqual(downloaded.cgImage?.height, image.cgImage?.height)

        XCTAssertNotNil(cached)
        XCTAssertEqual(cached?.cgImage?.width, image.cgImage?.width)
        XCTAssertEqual(cached?.cgImage?.height, image.cgImage?.height)

        XCTAssertNotNil(storedData)
    }

    func test_fetchImageFromCache_corruptedData_returnsNilAndRemovesCorruptedFile() throws {
        let url = URL(string: "https://example.com/corrupted.png")!
        let key = cacheKey(for: url)

        try localStorage.save(Data("not an image".utf8), forKey: key, storageType: .caches)

        let fetched = try sut.fetchImageFromCache(url: url)

        XCTAssertNil(fetched)
        XCTAssertEqual(localStorage.removedKeys, [key])
    }

    func test_downloadImage_invalidStatusCode_throwsInvalidServerResponseCode() async {
        let url = URL(string: "https://example.com/404.png")!

        URLProtocolDownloadMock.responseData = Data()
        URLProtocolDownloadMock.response = HTTPURLResponse(
            url: url,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )

        do {
            _ = try await sut.downloadImage(from: url)
            XCTFail("Expected invalidServerResponseCode")
        } catch let error as NetworkError {
            guard case .invalidServerResponseCode(let code) = error else {
                return XCTFail("Expected invalidServerResponseCode, got \(error)")
            }
            XCTAssertEqual(code, 404)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_downloadImage_nonImageData_throwsInternalError() async {
        let url = URL(string: "https://example.com/bad-image.png")!

        URLProtocolDownloadMock.responseData = Data("not an image".utf8)
        URLProtocolDownloadMock.response = HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        do {
            _ = try await sut.downloadImage(from: url)
            XCTFail("Expected internalError")
        } catch let error as NetworkError {
            guard case .internalError = error else {
                return XCTFail("Expected internalError, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}

// MARK: - Helpers

private extension ImageServiceTests {
    func makeImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2))
        return renderer.image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
    }

    func cacheKey(for url: URL) -> String {
        let data = Data(url.absoluteString.utf8)
        let digest = SHA256.hash(data: data)
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        return "image_cache_" + hex
    }
}

private final class LocalStorageSpy: LocalStorageProtocol {
    private var storage: [String: Data] = [:]
    private(set) var removedKeys: [String] = []

    func save<T: Encodable>(_ value: T, forKey key: String, storageType: StorageType) throws {
        let namespacedKey = makeKey(key, storageType: storageType)

        if let data = value as? Data {
            storage[namespacedKey] = data
        } else {
            storage[namespacedKey] = try JSONEncoder().encode(value)
        }
    }

    func fetch<T: Decodable>(forKey key: String, storageType: StorageType) throws -> T? {
        let namespacedKey = makeKey(key, storageType: storageType)

        guard let raw = storage[namespacedKey] else {
            return nil
        }

        if T.self == Data.self {
            return raw as? T
        }

        return try JSONDecoder().decode(T.self, from: raw)
    }

    func remove(forKey key: String, storageType: StorageType) throws {
        let namespacedKey = makeKey(key, storageType: storageType)
        storage.removeValue(forKey: namespacedKey)
        removedKeys.append(key)
    }

    func clear(storageType: StorageType) throws {
        let prefix = "\(storageTypeKey(storageType))::"
        storage.keys
            .filter { $0.hasPrefix(prefix) }
            .forEach { storage.removeValue(forKey: $0) }
    }

    private func makeKey(_ key: String, storageType: StorageType) -> String {
        "\(storageTypeKey(storageType))::\(key)"
    }

    private func storageTypeKey(_ storageType: StorageType) -> String {
        switch storageType {
        case .documents:
            return "documents"
        case .caches:
            return "caches"
        }
    }
}

private final class URLProtocolDownloadMock: URLProtocol {
    static var response: URLResponse?
    static var responseData: Data?
    static var error: Error?
    static var requestCount = 0

    static func reset() {
        response = nil
        responseData = nil
        error = nil
        requestCount = 0
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        URLProtocolDownloadMock.requestCount += 1

        if let error = URLProtocolDownloadMock.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let response = URLProtocolDownloadMock.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        if let data = URLProtocolDownloadMock.responseData {
            client?.urlProtocol(self, didLoad: data)
        }

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
