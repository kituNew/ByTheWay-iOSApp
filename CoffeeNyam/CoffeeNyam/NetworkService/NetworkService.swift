//
//  FoundersNetworkService.swift
//  Founders
//
//  Created by Zaitsev Vladislav on 05.03.2026.
//

import Foundation
import SwiftUI
import CryptoKit

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let tokenViewModel: TokenViewModelProtocol
    
    init(session: URLSession = .shared, tokenViewModel: TokenViewModelProtocol) {
        self.session = session
        self.tokenViewModel = tokenViewModel
    }

    func request<Request: Encodable, Response: Decodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) async throws -> Response {
        let urlRequest = try createURLRequest(
            endpoint: endpoint,
            requestDTO: requestDTO
        )
        
        let (data, response) = try await session.data(for: urlRequest)

        try validateResponse(response)

        return try parseResponse(data: data)
    }

    private func createURLRequest<Request: Encodable>(
        endpoint: Endpoint,
        requestDTO: Request
    ) throws -> URLRequest {
        guard let baseURL = endpoint.baseURL else {
            throw NetworkError.internalError
        }

        var urlComponents = URLComponents(url: baseURL, resolvingAgainstBaseURL: true)
        urlComponents?.path = endpoint.path

        guard var components = urlComponents else {
            throw NetworkError.internalError
        }

        applyQueryParameters(to: &components, queryParameters: endpoint.queryParameters)

        guard let url = components.url else {
            throw NetworkError.internalError
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = endpoint.method

        applyHeaders(to: &urlRequest, headers: endpoint.headers)
        
        if endpoint.isTokenRequired, let token = tokenViewModel.getToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if endpoint.method != HTTPMethod.get {
            try configureRequestBody(
                for: &urlRequest,
                requestDTO: requestDTO
            )
        }

        return urlRequest
    }
    
    private func applyHeaders(to request: inout URLRequest, headers: [String: String]?) {
        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
    }
    
    private func applyQueryParameters(to urlComponents: inout URLComponents, queryParameters: [String: String]?) {
        guard let queryParameters = queryParameters, !queryParameters.isEmpty else { return }
        
        let queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        urlComponents.queryItems = (urlComponents.queryItems ?? []) + queryItems
    }

    private func configureRequestBody<Request: Encodable>(
        for request: inout URLRequest,
        requestDTO: Request
    ) throws {
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestDTO)
    }

    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknownError
        }

        let statusCode = httpResponse.statusCode

        if !(200...299).contains(statusCode) {
            throw NetworkError.invalidServerResponseCode(statusCode)
        }
    }

    private func parseResponse<Response: Decodable>(
        data: Data
    ) throws -> Response {
        return try decoder.decode(Response.self, from: data)
    }
}
