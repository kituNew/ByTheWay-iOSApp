//
//  UserPathchRequest.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

struct UserPatchRequest: RequestDTO {
    var name: String?
    var phone: String
    var email: String?
    var address: String?
    
    init(
        name: String? = nil,
        phone: String,
        email: String? = nil,
        myAddress: String? = nil,
    ) {
        self.name = name
        self.phone = phone
        self.email = email
        self.address = myAddress
    }
    
    init(user: User) {
        self.init(name: user.name, phone: user.phone, email: user.email, myAddress: user.myAddress)
    }
}
