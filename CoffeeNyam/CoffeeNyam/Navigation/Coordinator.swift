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
    @Published var user: User = User(id: UUID(), email: "")
    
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
}
