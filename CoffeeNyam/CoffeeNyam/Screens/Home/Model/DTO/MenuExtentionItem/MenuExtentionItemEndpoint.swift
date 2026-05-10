//
//  MenuExtentionItemEndpoint.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 10.07.2025.
//

import Foundation

struct MenuExtentionItemEndpoint: Endpoint {
    var baseURL = APIRoutes().baseURL
    
    var path: String = APIRoutes().getMenuItem

    var method = HTTPMethod.get

    var headers: [String: String]?
    
    var queryParameters: [String : String]?

    var loginString: String? // = "Admin:hashedpassword"
    
    var isTokenRequired: Bool = false
        
    init(itemId: String) {
        path = APIRoutes().getMenuItem
            .replacingOccurrences(of: "<brandId>", with: APIRoutes.brandID)
            .replacingOccurrences(of: "<itemId>", with: itemId)
    }
}
