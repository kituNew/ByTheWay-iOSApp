//
//  RegistrationViewModel.swift
//  SportApp
//
//  Created by Zaitsev Vladislav on 08.07.2025.
//

import Foundation
import Combine
import JWTDecode

class RegistrationViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoadingCode = false
    
    func register(email: String, password: String) {
        Task {
            do {
                let _: UserDTO = try await GiveUserToDB(email: email, password: password)
                // TODO: эта часть вообще не рабочая, так как Бэк никогда не успевает создать токен, нужно по-хоррошему договориться, чтобы запись в бд возвращала токен и как мы договоримся эту часть нужно переделать, а пока так
                let newToken = try await getTocken(email: email, password: password)
                
                NetworkService.shared.token = newToken
                
                let jwt = try decode(jwt: newToken)
                guard let idUser = jwt["sub"].string else { return }
                guard let idUserUUID = UUID(uuidString: idUser) else { return }
                
                await MainActor.run {
                    user = User(id: idUserUUID, email: email)
                }
            } catch {
                print(error)
            }
        }
    }
    
    func GiveUserToDB(email: String, password: String) async throws -> UserDTO {
        let registerEndpoint = RegisterEndpoint()
        let registerRequest = RegisterRequest(email: email, password: password)
        
        let registerResponses: UserDTO = try await NetworkService.shared.request(
            endpoint: registerEndpoint,
            requestDTO: registerRequest
        )
        
        return registerResponses
    }
    
    func getTocken(email: String, password: String) async throws -> String {
        let loginEndpoint = LoginEndpoint()
        let loginRequest = LoginRequest(email: email, password: password)
        
        let loginResponses: TokenDTO = try await NetworkService.shared.request(
            endpoint: loginEndpoint,
            requestDTO: loginRequest
        )
        
        return loginResponses.token
    }
    
    func login(email: String, password: String) {
        Task {
            do {
                let newToken = try await getTocken(email: email, password: password)
                print(newToken)
                NetworkService.shared.token = newToken //TODO: Починить KeyChain
                loadUser(newToken)
            } catch {
                print(error)
            }
        }
    }
    
    func loadUser(_ token: String) {
        Task {
            do {
                let jwt = try decode(jwt: token) //TODO: Сделать проверку подписи
                guard let idUser = jwt["sub"].string else { return }
                
                let userEndpoint = UserEndpoint(userId: idUser)
                let userRequest = UserRequest()
                
                let userResponses: UserDTO = try await NetworkService.shared.request(
                    endpoint: userEndpoint,
                    requestDTO: userRequest
                )
                await MainActor.run {
                    user = User(dto: userResponses)
                }
            } catch {
                print(error)
            }
        }
    }
    
    func zalushka(email: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.user = User(id: UUID(), email: email)
        }
    }
}



extension RegistrationViewModel {
    func isNumberValid(_ number: String) -> Bool {
        let numberRegex = "^\\+7 \\(\\d{3}\\) \\d{3}-\\d{2}-\\d{2}$"
        return NSPredicate(format: "SELF MATCHES %@", numberRegex).evaluate(with: number)
    }
    
    
    func formatPhoneNumber(_ number: String) -> String {
        if number.count == 2 || number.count == 0 {
            return ""
        }
        
        var digitsOnly = number.filter { $0.isNumber }
        
        if digitsOnly.hasPrefix("7") || digitsOnly.hasPrefix("8") {
            digitsOnly.removeFirst()
        }

        if digitsOnly.count > 10 {
            digitsOnly = String(digitsOnly.prefix(10))
        }

        var formattedNumber = "+7 "

        if digitsOnly.count >= 3 {
            formattedNumber += "(\(digitsOnly.prefix(3))"
            digitsOnly.removeFirst(3)
        } else if digitsOnly.count > 0 {
            formattedNumber += "(\(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 3 {
            formattedNumber += ") \(digitsOnly.prefix(3))"
            digitsOnly.removeFirst(3)
        } else if digitsOnly.count > 0 {
            formattedNumber += ") \(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 2 {
            formattedNumber += "-\(digitsOnly.prefix(2))"
            digitsOnly.removeFirst(2)
        } else if digitsOnly.count > 0 {
            formattedNumber += "-\(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 2 {
            formattedNumber += "-\(digitsOnly.prefix(2))"
        } else if digitsOnly.count > 0 {
            formattedNumber += "-\(digitsOnly)"
            digitsOnly.removeAll()
        }

        return formattedNumber
    }
    
    func formatCode(_ code: String) -> String {
        guard code.count > 4 else {
            return code
        }
        
        return code
    }
}



extension RegistrationViewModel {
    func sendCode(phoneNumber: String) {
        
    }
    
    func checkCode(phoneNumber: String, code: String, ifValideCode: @escaping (() -> Void)) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            ifValideCode()
        }
    }
}


//1. ПОСТ: Закидывание пользователя в БД
//2. ПОСТ: возвращение токина по email и password
//3. ГЕТ: получение информации о пользователе по токину
