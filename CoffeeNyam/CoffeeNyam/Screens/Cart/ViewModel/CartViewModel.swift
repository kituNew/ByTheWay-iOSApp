//
//  CartViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import Foundation
import Combine

class CartViewModel: ObservableObject {
    @Published var items = OrderedMap<MenuItem, Int>()
    @Published var cutlery: Int = 1
    @Published var address: Address = Address.nearestAddress ?? .firstAddress
    @Published var deliveryAddress: String = ""
    @Published var comment: String = ""
    @Published var timeToGetOrder: Date? = nil
    
    lazy var getAddress: () -> String = { "" }
    lazy var setAddress: (String) -> Void = { _ in }
    lazy var addOrder: (Order) -> Void = { _ in }
    
    var timeToCook: Int {
        items.reduce(0) { partial, pair in
            let (item, count) = pair
            return max(partial, count * item.cookingTime)
        }
    }
    
    func makeOrder(mode: DeliveryMode) -> Order {
        let newDate = Calendar.current.date(byAdding: .minute, value: timeToCook, to: Date()) ?? Date()
        let order = Order(cart: items, cutlery: cutlery, address: mode == .delivery ? Address.nearestAddress ?? address : address, deliveryAdress: mode == .delivery ? deliveryAddress : nil, comment: comment, timeToGetOrder: timeToGetOrder ?? newDate, timeToMakeOrder: Date())
        addOrder(order)
        return order
    }
    
    func resetInformation() {
        items.removeAll()
        cutlery = 1
        address = Address.nearestAddress ?? .firstAddress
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
        if let size = item.size {
            x += size.extraPrice
        }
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
}
