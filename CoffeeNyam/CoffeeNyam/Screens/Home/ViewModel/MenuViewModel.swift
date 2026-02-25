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
    @Published var slides: [PromoImageSlide] = []
    @Published var sizes: [MenuItemSize] = []
    @Published var error: Error?
    
    typealias ToppingsByCategory = OrderedMap<ToppingCategory, [Topping]>
    @Published var categoryToToppings: OrderedMap<MenuCategory, ToppingsByCategory> = [:]

    
    func load() {
        categories = [.init(name: "Кофе"), .init(name: "Десерты"), .init(name: "Напитки")]
        
        
        categoryToToppings = [
            categories[0]: [.init(name: "Молоко", isSingleSelect: true): [Topping(name: "Молоко коровье", price: 0, placeholderImage: "mug"),
                                                    Topping(name: "Молоко кокосовое", price: 100, placeholderImage: "mug.fill", placeholderColor: (241, 236, 224)),
                                                    Topping(name: "Молоко банановое", price: 100, placeholderImage: "mug.fill", placeholderColor: (255, 228, 140))],
                            .init(name: "Сироп"): [Topping(name: "Солённая карамель", price: 100, placeholderImage: "drop.fill", placeholderColor: (181, 106, 65)),
                                                    Topping(name: "Кокосовый", price: 100, placeholderImage: "drop.fill", placeholderColor: (241, 236, 224)),
                                                   Topping(name: "Ореховый", price: 100, placeholderImage: "drop.fill", placeholderColor: (119, 63, 26))],
                            .init(name: "Сахар"): [Topping(name: "Сахар", price: 0, placeholderImage: "stop"),
                                                   Topping(name: "Рафинированный сахар", price: 0, placeholderImage: "stop.fill", placeholderColor: (128, 64, 48))],
                            .init(name: "Температура"): [Topping(name: "Подогреть", price: 0)]],
            categories[1]: [.init(name: "Полить"): [Topping(name: "Сливками", price: 50, placeholderImage: "drop")]],
            categories[2]: [.init(name: "Сахар"): [Topping(name: "Сахар", price: 0, placeholderImage: "stop"),
                                                   Topping(name: "Тростниковый сахар", price: 0, placeholderImage: "stop.fill", placeholderColor: (128, 64, 48))]]
        ]
        
        
        sizes = [.init(name: "S", volume: 250, extraPrice: 0), .init(name: "M", volume: 350, extraPrice: 50), .init(name: "L", volume: 450, extraPrice: 150)]
        
        
        items = [MenuItem(name: "Латте", price: 200, category: categories[0], sizes: sizes, isFavorite: true),
                 MenuItem(name: "Капучино", price: 250, category: categories[0], sizes: sizes),
                 MenuItem(name: "Эсперссо", price: 220, category: categories[0], withMilk: false),
                 MenuItem(name: "Американо", price: 300, category: categories[0], sizes: [sizes[0], sizes[1]], withMilk: false),
                 
                 MenuItem(name: "Трубочка", price: 500, category: categories[1]),
                 MenuItem(name: "Тирамису", price: 700, category: categories[1]),
                 MenuItem(name: "Торт Наполеон", price: 800, category: categories[1]),
                 MenuItem(name: "Торт Медовый", price: 300, category: categories[1]),
                 
                 MenuItem(name: "Кола", price: 100, category: categories[2]),
                 MenuItem(name: "Вода", price: 50, category: categories[2]),
                 MenuItem(name: "Чай Зелёный", price: 100, category: categories[2]),
                 MenuItem(name: "Чай Чёрный", price: 100, category: categories[2]),
        ]
        
        //их надо удалить
        seasonsItems = [
            MenuItem(name: "Тыквенный Латте", price: 500, category: categories[0]),
            MenuItem(name: "Альпийский чай", price: 300, category: categories[2]),
            MenuItem(name: "Раф", price: 300, category: categories[0], sizes: [sizes[0], sizes[1]]),
            MenuItem(name: "Чизкейк", price: 500, category: categories[1]),
        ]
                
        
        categories = [.init(name: "Вторые блюда"), .init(name: "Десерты"), .init(name: "Напитки")]
        
        
        categoryToToppings = [
            categories[0]: [.init(name: "Молоко", isSingleSelect: true): [Topping(name: "Молоко коровье", price: 0, placeholderImage: "mug"),
                                                    Topping(name: "Молоко кокосовое", price: 100, placeholderImage: "mug.fill", placeholderColor: (241, 236, 224)),
                                                    Topping(name: "Молоко банановое", price: 100, placeholderImage: "mug.fill", placeholderColor: (255, 228, 140))],
                            .init(name: "Сироп"): [Topping(name: "Солённая карамель", price: 100, placeholderImage: "drop.fill", placeholderColor: (181, 106, 65)),
                                                    Topping(name: "Кокосовый", price: 100, placeholderImage: "drop.fill", placeholderColor: (241, 236, 224)),
                                                   Topping(name: "Ореховый", price: 100, placeholderImage: "drop.fill", placeholderColor: (119, 63, 26))],
                            .init(name: "Сахар"): [Topping(name: "Сахар", price: 0, placeholderImage: "stop"),
                                                   Topping(name: "Рафинированный сахар", price: 0, placeholderImage: "stop.fill", placeholderColor: (128, 64, 48))],
                            .init(name: "Температура"): [Topping(name: "Подогреть", price: 0)]],
            categories[1]: [.init(name: "Полить"): [Topping(name: "Сливками", price: 50, placeholderImage: "drop")]],
            categories[2]: [.init(name: "Сахар"): [Topping(name: "Сахар", price: 0, placeholderImage: "stop"),
                                                   Topping(name: "Тростниковый сахар", price: 0, placeholderImage: "stop.fill", placeholderColor: (128, 64, 48))]]
        ]
        
        items = [MenuItem(name: "Плов Узбекский", price: 200, category: categories[0], sizes: sizes, isFavorite: true),
                 MenuItem(name: "Плов Чайханский", price: 250, category: categories[0], sizes: sizes),
                 MenuItem(name: "Гуляш по-Восточному", price: 220, category: categories[0]),
                 MenuItem(name: "Ковурма Чучвара", price: 300, category: categories[0], sizes: [sizes[0], sizes[1]]),
                 
                 MenuItem(name: "Трубочка", price: 500, category: categories[1]),
                 MenuItem(name: "Тирамису", price: 700, category: categories[1]),
                 MenuItem(name: "Торт Наполеон", price: 800, category: categories[1]),
                 MenuItem(name: "Торт Медовый", price: 300, category: categories[1]),
                 
                 MenuItem(name: "Кола", price: 100, category: categories[2]),
                 MenuItem(name: "Вода", price: 50, category: categories[2]),
                 MenuItem(name: "Чай Зелёный", price: 100, category: categories[2]),
                 MenuItem(name: "Чай Чёрный", price: 100, category: categories[2]),
        ]
        
        
        slides = [
            .init(id: 0, imageName: "PromoMock1"),
            .init(id: 1, imageName: "PromoMock2"),
            .init(id: 2, imageName: "PromoMock3")
        ]
    }
}
