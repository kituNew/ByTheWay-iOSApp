//
//  PhoneEndpoint.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct PhoneEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String = APIRoutes().sendPhoneNumber

    var method = HTTPMethod.post

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = false
}
