//
//  CodeEndpoint.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct CodeEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String = APIRoutes().checkCode

    var method = HTTPMethod.get

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = false
    
    init (phone: String, code: String) {
        queryParameters = ["phone": phone, "code": code]
    }
}
