//
//  Address.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 03.03.2026.
//

import Foundation
import CoreLocation

enum Address: String, Identifiable, Equatable {
    case firstAddress
    case secondAssress
//    case delivery/*(address: String)*/
    
    var id: Int {
        switch self {
        case .firstAddress:
            return 0
        case .secondAssress:
            return 1
//        case .delivery/*(address: let address)*/:
//            return 2/*Int(address.hashValue)*/
        }
    }
    
    var name: String {
        switch self {
        case .firstAddress:
            return "Москва, ул. Королева, д. 1"
        case .secondAssress:
            return "Москва, ул. Пушкина, д. 19"
        }
    }
    
    private var coordinates: CLLocation {
        switch self {
        case .firstAddress:
            return CLLocation(latitude: 43.245000, longitude: 76.870000)
        case .secondAssress:
            return CLLocation(latitude: 56.752222, longitude: 37.615556)
        }
    }
    
    static func calcuateNearest(to userLocation: CLLocation) {
        let firstDistance = userLocation.distance(from: Address.firstAddress.coordinates)
        let secondDistance = userLocation.distance(from: Address.secondAssress.coordinates)
        
        nearestAddress = firstDistance <= secondDistance ? .firstAddress : .secondAssress
    }
    
    static var nearestAddress: Address? = nil
}
