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
