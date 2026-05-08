//
//  TokenViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.03.2026.
//

class TokenViewModel {
    private var token: String?
    
    static let shared = TokenViewModel()
    
    var networkService: NetworkService? = nil
    
    private init() {}
    
    func setToken(_ token: String?) {
        self.token = token
    }
    
    func getToken() -> String? {
        return token
    }
    
    func delite(logout: @escaping () -> Void) {
        //guard let networkService = networkService, let token = token else { return }
        
//        Task {
//            do {
//                //let _: Response = try await networkService.request(endpoint: Endpoint, requestDTO: Request)
//                logout()
//            } catch {
//                print(error)
//            }
//        }
        logout()
    }
}
