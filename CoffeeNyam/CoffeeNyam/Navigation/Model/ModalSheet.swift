//
//  ModalSheet.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

enum ModalSheet: Identifiable, Equatable {
    case menuTileDetails(tile: MenuItem)
    case cartDetails
    case cartGetPay
    case profile
    case favorites
    case registrationCode(phoneNumber: String)
    
    var id: Int {
        switch self {
        case .menuTileDetails:
            return 0
        case .cartDetails:
            return 1
        case .cartGetPay:
            return 2
        case .favorites:
            return 3
        case .profile:
            return 4
        case .registrationCode:
            return 5
        }
    }
}

extension ModalSheet {
    var isProfile: Bool {
        if case .profile = self {
            return true
        }
        return false
    }
}
