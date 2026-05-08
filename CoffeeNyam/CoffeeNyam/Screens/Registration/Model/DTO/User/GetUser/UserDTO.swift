//
//  UserDTO.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 09.07.2025.
//

import Foundation

struct UserDTO: Codable {
    var id: String
    var phone: String
    var email: String?
    
    init(user: User) {
        self.id = user.id.uuidString
        self.phone = user.phone
        self.email = user.email
    }
    
    init(
        id: String,
        phone: String,
        email: String? = nil,
    ) {
        self.id = id
        self.phone = phone
        self.email = email
    }
}
