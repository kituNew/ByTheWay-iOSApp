//
//  ModalSheet.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

enum ModalSheet: Identifiable {
    case menuTileDetails(tile: MenuItem)
    case cartDetails
    case cartGetPay
    
    var id: Int {
        switch self {
        case .menuTileDetails:
            return 0
        case .cartDetails:
            return 1
        case .cartGetPay:
            return 2
        }
    }
}
