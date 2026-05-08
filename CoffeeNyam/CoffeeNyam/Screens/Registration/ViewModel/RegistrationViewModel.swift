//
//  RegistrationViewModel.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 08.07.2025.
//

import Foundation
import Combine

class RegistrationViewModel: ObservableObject {
    @Published var isLoadingCode = false
    let networkService: NetworkServiceProtocol
    let tokenViewModel: TokenViewModelProtocol
    
    let phoneFormatter: Formatter
    let codeFormatter: Formatter
    let phoneValidator: Validator
    
    init(networkService: NetworkServiceProtocol,
         tokenViewModel: TokenViewModelProtocol,
    
         phoneFormatter: Formatter = PhoneFormatter(),
         codeFormatter: Formatter = CodeFormatter(),
         phoneValidator: Validator = PhoneValidator()
    ) {
        self.networkService = networkService
        self.tokenViewModel = tokenViewModel
        
        self.phoneFormatter = phoneFormatter
        self.codeFormatter = codeFormatter
        self.phoneValidator = phoneValidator
    }
    
    func sendUser(phone: String, completion: @escaping (Bool) -> Void) {
        Task {
            do {
                let response: PhoneRespone = try await networkService.request(
                    endpoint: PhoneEndpoint(),
                    requestDTO: PhoneRequest(phone: phone)
                )
                completion(response.message == "SMS code sent")
            } catch {
                print(error)
                completion(false)
            }
        }
    }
    
    func checkCode(phoneNumber: String, code: String, ifInvalideCode: @escaping (() -> Void), ifValideCode: @escaping (() -> Void)) {
        Task {
            do {
                let response: CodeRespone = try await networkService.request(
                    endpoint: CodeEndpoint(phone: phoneNumber, code: code),
                    requestDTO: CodeRequest()
                )
                if response.valide, let token = response.token {
                    tokenViewModel.setToken(token)
                    ifValideCode()
                } else {
                    ifInvalideCode()
                }
            } catch {
                ifInvalideCode()
            }
        }
    }
    
    func mockCheckCode(phoneNumber: String, code: String, ifInvalideCode: @escaping (() -> Void), ifValideCode: @escaping (() -> Void)) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            ifValideCode()
        }
    }
    
    
    func formatPhoneNumber(_ number: String) -> String { phoneFormatter.format(number) }
    
    func formatCode(_ code: String) -> String { codeFormatter.format(code) }
    
    func isNumberValid(_ number: String) -> Bool { phoneValidator.isValid(number) }
}
