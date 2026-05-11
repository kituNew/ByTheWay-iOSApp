//
//  ProfileViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 20.04.2026.
//

import Combine
import Foundation

class ProfileViewModel: ObservableObject {
    @Published var user: User?
    
    var mockphone: String? = nil
    lazy var setMockPhone: (String?) -> Void = { [weak self] in
        self?.mockphone = $0
    }
    
    let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    
    lazy var logout: () -> Void = {}
    
    func saveUser(name: String, phone: String, email: String, address: String) {
        saveUserLockal(name: name, phone: phone, email: email, address: address)
        saveUserRemote()
    }
    
    func saveUserLockal(name: String, phone: String, email: String, address: String) {
        guard user != nil else { return }
        user?.name = name
        user?.phone = phone
        user?.email = email
        if !address.isEmpty {
            user?.myAddress = address
        }
    }
    
    private func saveUserRemote() {
        guard let user = user else { return }
        Task {
            do {
                let userNew: UserDTO = try await networkService.request(endpoint: UserPatchEndpoint(), requestDTO: UserPatchRequest(user: user))
                
                if let message = userNew.message {
                    print(message)
                }
                if let details = userNew.details {
                    print(details)
                }
            } catch {
                print(error)
            }
        }
    }
    
    func deliteUser() {
        user = nil
    }
    
    func deliteAccount() {
        Task {
            do {
                let _: UserDeleteResponse = try await networkService.request(endpoint: UserDeleteEndpoint(), requestDTO: UserDeleteRequest())
                
                await MainActor.run {
                    logout()
                }
            } catch {
                logout()
            }
        }
    }
    
    func loadMockUser() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.user = User(phone: self?.mockphone ?? "71231231212")
        }
    }
    
    func loadUser() {
        Task {
            do {
                let userDTO: UserDTO = try await networkService.request(endpoint: UserEndpoint(), requestDTO: UserRequest())
                await MainActor.run {
                    self.user = User(dto: userDTO)
                }
            } catch {
                logout()
                print(error)
            }
        }
    }
}
