//
//  Address.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 03.03.2026.
//

import Foundation
import CoreLocation

struct Address: Identifiable, Equatable, Hashable {
    static func == (lhs: Address, rhs: Address) -> Bool {
        lhs.id == rhs.id
    }

    let id: String
    let address: String
    let coordinates: CLLocation
    
    init(id: String, address: String, coordinates: CLLocation) {
        self.id = id
        self.address = address
        self.coordinates = coordinates
    }
    
    init (dto: AddressDTO) {
        self.init(id: dto.address, address: dto.address, coordinates: CLLocation(latitude: Double(dto.coorditnates.lat), longitude: Double(dto.coorditnates.lng)))
    }
}
