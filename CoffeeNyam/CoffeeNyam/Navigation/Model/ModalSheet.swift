//
//  ModalSheet.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

enum ModalSheet: Identifiable {
    case none
    
    var id: Int {
        switch self {
        case .none:
            return 0
        }
    }
}
