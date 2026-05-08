//
//  RefreshEndpoint.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct RefreshEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String = APIRoutes().refreshToken

    var method = HTTPMethod.post

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String?
    
    var isTokenRequired: Bool = false
}
