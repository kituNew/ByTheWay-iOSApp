//
//  CartViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import Foundation
import Combine
import CoreLocation
import SwiftUI

class CartViewModel: ObservableObject {
    @Published var items = OrderedMap<MenuItem, Int>()
    @Published var cutlery: Int = 1
    @Published var address: Address? = nil
    @Published var deliveryAddress: String = ""
    @Published var comment: String = ""
    @Published var timeToGetOrder: Date? = nil
    @Published var mode: DeliveryMode = .pickup
    
    var nearestAddress: Address? = nil
    
    let networkService: NetworkServiceProtocol
    @Published var addresses: [Address] = []
    
    let paymentService: PaymentWebSocketServiceProtocol
        
    init(networkService: NetworkServiceProtocol, paymentService: PaymentWebSocketServiceProtocol) {
        self.networkService = networkService
        self.paymentService = paymentService
    }
        
    var timeToCook: Int {
        items.reduce(0) { partial, pair in
            let (item, count) = pair
            return max(partial, count * item.cookingTime)
        }
    }
    
    func makeOrder(id: UUID = UUID()) throws -> Order {
        guard let orderAddress = (mode == .delivery ? nearestAddress ?? address : address) ?? addresses.first else {
            throw CancellationError()
        }
        let newDate = Calendar.current.date(byAdding: .minute, value: timeToCook, to: Date()) ?? Date()
        let order = Order(id: id, cart: items, cutlery: cutlery, address: orderAddress, deliveryAdress: mode == .delivery ? deliveryAddress : nil, comment: comment, timeToGetOrder: timeToGetOrder ?? newDate, timeToMakeOrder: Date())
        return order
    }
    
    func resetInformation() {
        items.removeAll()
        cutlery = 1
        address = nearestAddress ?? addresses.first
        deliveryAddress = ""
        comment = ""
        timeToGetOrder = Date()
    }
    
    func add(_ item: MenuItem) {
        items[item, default: 0] += 1
    }
    
    func updateCart(_ item: MenuItem, _ quanity: Int) {
        if quanity > 0 {
            items[item, default: 0] += quanity
        } else {
            if let (key, value) = items.first(where: { $0.key.name == item.name }) {
                let newValue = value - 1
                items[key] = (newValue > 0) ? newValue : nil
            }
        }
    }
    
    var summCount: Int {
        var sum: Double = 0
        for (item, key) in items {
            sum += pricePerItem(item, key)
        }
        return Int(sum)
    }
    
    var pricePerItem: (MenuItem, Int) -> Double = { item, key in
        var x = item.price
//        if let size = item.size {
//            x += size.extraPrice
//        }
        for topping in item.toppings {
            x += topping.price
        }
        return Double(key) * x
    }
    
    var countItems: (MenuItem) -> Int {
        { [unowned self] item in
            let sitems = self.items.filter { $0.key.name == item.name }
            return sitems.reduce(0) { $0 + $1.value }
        }
    }
    
    func loadAddress(userLocation: CLLocation?, falture: @escaping () -> Void) {
        guard !AppLaunchConfiguration.shouldUseMockMenu else {
            loadMockAddress(userLocation: userLocation, falture: falture)
            return
        }
        
        Task {
            do {
                let addressesDto: [AddressDTO] = try await networkService.request(
                    endpoint: AddressEndpoint(),
                    requestDTO: AddressRequest()
                )
                
                let addresses_: [Address] = addressesDto.map { Address.init(dto: $0) }
                
                await MainActor.run {
                    addresses = addresses_
                    
                    if let userLocation = userLocation {
                        address = addresses.min { lhs, rhs in
                            userLocation.distance(from: lhs.coordinates) < userLocation.distance(from: rhs.coordinates)
                        }
                    } else {
                        address = nil
                    }
                }
            } catch {
                falture()
                print(error)
            }
        }
    }
    
    func loadMockAddress(userLocation: CLLocation? = CLLocation(latitude: 56.752222, longitude: 37.615556), falture: @escaping () -> Void = {}) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self else { return }
            self.addresses = [
                Address(id: "1", address: "Красный проспект 33", coordinates: CLLocation(latitude: 43.245000, longitude: 76.870000)),
                Address(id: "2", address: "улица Державина 1", coordinates: CLLocation(latitude: 56.752222, longitude: 37.615556))
            ]
            
            if let userLocation = userLocation {
                self.address = addresses.min { lhs, rhs in
                    userLocation.distance(from: lhs.coordinates) < userLocation.distance(from: rhs.coordinates)
                }
                self.nearestAddress = address
            } else {
                falture()
                self.address = nil
            }
        }
    }
    
    func pay(openURL: @escaping (URL) -> Void, complitionPay: @escaping (Result<Order, Error>) -> Void) {
        sendOrder { [weak self] in
            switch $0 {
            case .success(let (url, order)):
                openURL(url)
                if let socketURL = URL(string: (APIRoutes().socketURLString + APIRoutes().supscribeToStatusOfPay).replacingOccurrences(of: "<orderId>", with: order.id.uuidString)) {
                    self?.paymentService.waitPaymentResult(socketURL: socketURL, order: order, complitionPay: complitionPay)
                } else {
                    complitionPay(.failure(CancellationError()))
                }
            case .failure(let error):
                complitionPay(.failure(error))
            }
        }
    }
    
    func sendOrder(complitionSend: @escaping (Result<(URL, Order), Error>) -> Void) {
        Task {
            do {
                let sendResponse: OrderDTO = try await networkService.request(
                    endpoint: OrderEndpoint(),
                    requestDTO: OrderRequest(order: try makeOrder())
                )
                
                if let url = URL(string: sendResponse.url), let id = UUID(uuidString: sendResponse.id), let order = try? makeOrder(id: id) {
                    complitionSend(.success((url, order)))
                } else {
                    complitionSend(.failure(CancellationError()))
                }
            } catch {
                complitionSend(.failure(error))
            }
        }
    }
    
    
    func payMock(openURL: @escaping (URL) -> Void, complitionPay: @escaping (Result<Order, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self else {
                complitionPay(.failure(CancellationError()))
                return
            }
            do {
                complitionPay(.success(try self.makeOrder()))
            } catch {
                complitionPay(.failure(error))
            }
        }
    }
}
