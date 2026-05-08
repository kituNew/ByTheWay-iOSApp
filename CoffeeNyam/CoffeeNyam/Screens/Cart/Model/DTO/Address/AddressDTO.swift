//
//  AddressDTO.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 09.07.2025.
//

import Foundation

struct AddressDTO: Codable {
    let address: String
    let coorditnates: CodeitnatesDTO
}

struct CodeitnatesDTO: Codable {
    let lat: Double
    let lng: Double
}
