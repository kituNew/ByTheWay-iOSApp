//
//  Coordinator.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 02.07.2025.
//

import SwiftUI
import Combine

class Coordinator: ObservableObject {
    @Published var startPath = NavigationPath()
    @Published var presentedSheet: ModalSheet?
    @Published var user: User = User(id: UUID(), phone: "")
    
    lazy var getAddress: () -> String = { self.user.myAddress ?? "" }
    lazy var setAddress: (String) -> Void = { self.user.myAddress = $0 }
    lazy var addOrder: (Order) -> Void = { self.user.orders.append($0) }
    
    var logout: () -> Void = {}
    
    func presentSheet(_ sheet: ModalSheet) {
        presentedSheet = sheet
    }
    
    func dismissSheet() {
        presentedSheet = nil
    }
    
//    func updateUser() {
//        Task {
//            let userEndpoint = UserPatchEndpoint(userId: user.id.uuidString)
//            let userRequest = UserDTO(user: user)
//            
//            do {
//                let _: UserDTO = try await NetworkService.shared.request(
//                    endpoint: userEndpoint,
//                    requestDTO: userRequest
//                )
//                //print(respone)
//            } catch {
//                print(error)
//            }
//        }
//    }
    
    var regularSheetBinding: Binding<ModalSheet?> {
        Binding(
            get: {
                guard let sheet = self.presentedSheet, !sheet.isProfile else {
                    return nil
                }
                return sheet
            },
            set: { newValue in
                if newValue == nil, let current = self.presentedSheet, !current.isProfile {
                    self.presentedSheet = nil
                }
            }
        )
    }

    var fullScreenBinding: Binding<ModalSheet?> {
        Binding(
            get: {
                guard let sheet = self.presentedSheet, sheet.isProfile else {
                    return nil
                }
                return sheet
            },
            set: { newValue in
                if newValue == nil, let current = self.presentedSheet, current.isProfile {
                    self.presentedSheet = nil
                }
            }
        )
    }
    
    func saveUser(name: String, phone: String, email: String, address: String) {
        user.name = name
        user.phone = phone
        user.email = email
        if !address.isEmpty {
            user.myAddress = address
        }
    }
    
    func deliteUser() {
        user = User(id: UUID(), phone: "")
    }
    
    func deliteAccount() {
        TokenViewModel.shared.delite(logout: logout)
    }
}
