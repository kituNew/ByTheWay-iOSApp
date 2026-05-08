//
//  UserDTO.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 09.07.2025.
//

import Foundation

struct UserDTO: Codable {
    var id: String
    var name: String?
    var phone: String
    var email: String?
    var myAddress: String?
    
    let message: String?
    let details: String?
    
    init(
        id: String,
        name: String? = nil,
        phone: String,
        email: String? = nil,
        myAddress: String? = nil
    ) {
        self.id = id
        self.name = name
        self.phone = phone
        self.email = email
        self.myAddress = myAddress
        
        self.message = nil
        self.details = nil
    }
    
    init(user: User) {
        self.init(id: user.id.uuidString, name: user.name, phone: user.phone, email: user.email, myAddress: user.myAddress)
    }
}
