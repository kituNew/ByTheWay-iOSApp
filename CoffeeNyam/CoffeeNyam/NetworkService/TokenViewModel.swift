//
//  TokenViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.03.2026.
//

class TokenViewModel: TokenViewModelProtocol {
    let keychain = KeychainStore()
    
    weak var networkService: NetworkServiceProtocol?
        
    func setToken(_ token: String) {
        do {
            try keychain.save(token, for: "accessToken")
        } catch {
            print("Failed to save token to Keychain: \(error)")
        }
    }
    
    func getToken() -> String? {
        return try? keychain.read(for: "accessToken")
    }
    
    func deliteToken() {
        do {
            try keychain.delete(for: "accessToken")
        } catch {
            print("Failed to delete token from Keychain: \(error)")
        }
    }
    
    func refreshToken(falture: (() -> Void)? = nil) {
        guard let networkService = networkService, let token = getToken() else { falture?(); return }
        
        Task {
            do {
                let tokenResponse: RefreshRespone = try await networkService.request(
                    endpoint: RefreshEndpoint(),
                    requestDTO: RefreshRequest(oldToken: token)
                )
                if let newToken = tokenResponse.token, newToken != token {
                    await MainActor.run {
                        setToken(newToken)
                    }
                }
            } catch {
                falture?()
                print(error)
            }
        }
    }
}
