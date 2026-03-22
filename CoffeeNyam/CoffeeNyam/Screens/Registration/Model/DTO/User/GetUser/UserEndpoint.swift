//
//  UserEndpoint.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct UserEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var userId: String

    var path: String

    var method = HTTPMethod.get

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = true
    
    var token: String?
    
    init(userId: String) {
        self.userId = userId
        path = APIRoutes().getUserInfo.replacingOccurrences(of: "<id>", with: userId)
    }
}
