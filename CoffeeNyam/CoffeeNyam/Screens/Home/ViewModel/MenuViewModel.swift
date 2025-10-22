//
//  MenuViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import Combine
import Foundation

class MenuViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var categories: [MenuCategory] = []
    @Published var items: [MenuItem] = []
    @Published var seasonsItems: [MenuItem] = []
    @Published var error: Error?
    
    func load() {
        items = [MenuItem(name: "Латте", price: 200, category: .coffee),
                 MenuItem(name: "Капучино", price: 250, category: .coffee),
                 MenuItem(name: "Эсперссо", price: 220, category: .coffee),
                 MenuItem(name: "Американо", price: 300, category: .coffee),
                 
                 MenuItem(name: "Трубочка", price: 500, category: .dessert),
                 MenuItem(name: "Тирамису", price: 700, category: .dessert),
                 MenuItem(name: "Жижа в кепке", price: 800, category: .dessert),
                 MenuItem(name: "Зынга", price: 300, category: .dessert),
                 
                 MenuItem(name: "Пиво", price: 900, category: .drink),
                 MenuItem(name: "Водка", price: 100, category: .drink),
                 MenuItem(name: "Егермейстер", price: 2000, category: .drink),
                 MenuItem(name: "Виски", price: 700, category: .drink),
//                 MenuItem(name: "Егермейстер", price: 2000, category: .drink),
//                 MenuItem(name: "Виски", price: 700, category: .drink),
//                 MenuItem(name: "Егермейстер", price: 2000, category: .drink),
//                 MenuItem(name: "Виски", price: 700, category: .drink),
        ]
        categories = [.coffee, .dessert, .drink]
        
        seasonsItems = [
            MenuItem(name: "Тыквенный Латте", price: 500, category: .coffee),
            MenuItem(name: "Водка на кокосовом", price: 400, category: .drink),
            MenuItem(name: "Латте на хуесосовом, с запахом хуя", price: 1000, category: .dessert),
            MenuItem(name: "Мяу-Мяу сладкий", price: 4000, category: .dessert),
        ]
    }
}
