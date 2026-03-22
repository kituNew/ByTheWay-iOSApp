//
//  TokenViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.03.2026.
//

class TokenViewModel {
    private var token: String?
    
    static let shared = TokenViewModel()
    
    private init() {}
    
    func setToken(_ token: String) {
        self.token = token
    }
    
    func getToken() -> String? {
        return token
    }
}
