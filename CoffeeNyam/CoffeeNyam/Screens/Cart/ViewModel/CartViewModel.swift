//
//  CartViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import Foundation
import Combine

class CartViewModel: ObservableObject {
    @Published var items: [MenuItem: Int] = [:]
    
    func add(_ item: MenuItem) {
        items[item, default: 0] += 1
    }
    
    func updateCart(_ item: MenuItem, _ q: Int) {
        guard let itemQ = items[item] else { return }
        items[item] = itemQ + q
        if items[item] == 0 {
            items[item] = nil
        }
    }
}
