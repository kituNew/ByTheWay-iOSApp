//
//  MenuEndpoint.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct MenuEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String

    var method = HTTPMethod.get

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = false 
        
    init() {
        path = APIRoutes().getBrandsMenu.replacingOccurrences(of: "<brandId>", with: APIRoutes.brandID)
    }
}
