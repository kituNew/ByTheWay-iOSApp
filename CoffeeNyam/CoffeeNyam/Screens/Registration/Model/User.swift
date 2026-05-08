//
//  User.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

import Foundation

struct User: Identifiable, Hashable {
    var id: UUID
    var name: String?
    var phone: String
    var email: String?
    
    var orders: [Order] = []
    var myAddress: String?
    
    
    init(dto: UserDTO) {
        if let uuid = UUID(uuidString: dto.id) {
            self.id = uuid
        } else {
            self.id = UUID()
        }
        self.phone = dto.phone
        self.email = dto.email
    }
    
    init(
        id: UUID,
        phone: String,
        email: String? = nil,
    ) {
        self.id = id
        self.phone = phone
        self.email = email
    }
}
