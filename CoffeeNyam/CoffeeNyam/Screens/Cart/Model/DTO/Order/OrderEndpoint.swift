//
//  OrderEndpoint.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct OrderEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String

    var method = HTTPMethod.post

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = true
        
    init() {
        path = APIRoutes().makeOrder.replacingOccurrences(of: "<brandId>", with: APIRoutes.brandID)
    }
}
