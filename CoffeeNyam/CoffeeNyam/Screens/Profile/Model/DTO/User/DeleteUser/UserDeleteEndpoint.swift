//
//  UserDeleteEndpoint.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct UserDeleteEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String = APIRoutes().getProfile

    var method = HTTPMethod.delete

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = true
}
