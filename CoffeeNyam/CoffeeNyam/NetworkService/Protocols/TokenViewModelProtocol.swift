//
//  TokenViewModelProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

protocol TokenViewModelProtocol: AnyObject {
    var networkService: NetworkServiceProtocol? { set get }
    func setToken(_ token: String)
    func getToken() -> String?
    func deliteToken()
    func refreshToken(falture: (() -> Void)?)
}
