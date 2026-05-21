//
//  MenuViewModel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import Combine
import Foundation
import UIKit

class MenuViewModel: ObservableObject {
    @Published var categories: [MenuCategory] = []
    @Published var items: [MenuItem] = []
    @Published var slides: [PromoImageSlide] = []
    @Published var gruppedItems: [String: [MenuItem]] = [:]
    
    @Published var isLoadingItems: Bool = false
    @Published var errorItems: Error?
    
    // Потом удалить
    @Published var sizes: [MenuItemSize] = []
    @Published var seasonsItems: [MenuItem] = []
    
    
    let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    var isDisableProfileButton: Bool { isLoadingItems || errorItems != nil }
    
    @Published var currentOrder: Order? = nil
    
    lazy var setOrder: (Order) -> Void = { [weak self] order in
        self?.currentOrder = order
    }
    
    @Published var categoryToToppings: [String: MenuCategory] = [:]
    
    
    static var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    
    func load() {
        loadMockMenu(delay: 2.5)
    }

    func loadMockMenu(delay: TimeInterval = 0) {
        errorItems = nil
        isLoadingItems = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            
            self.categories = [.init(id: "0", name: "Вторые блюда", toppings: [
                Topping(id: "0", name: "Долма", price: 100, placeholderImage: "Dolma"),
                Topping(id: "1", name: "Айчичук", price: 150, placeholderImage: "Aichichuk"),
                Topping(id: "2", name: "Лук", price: 50, placeholderImage: "Luk"),
                Topping(id: "3", name: "Казы", price: 100, placeholderImage: "Kazi"),
                Topping(id: "4", name: "Чеснок", price: 50, placeholderImage: "Chestnok"),
                Topping(id: "5", name: "Гранат", price: 300, placeholderImage: "Granat")]),
                
                .init(id: "1", name: "Шаурма", toppings:
                        [Topping(id: "6", name: "Сметана", price: 150)]),
                .init(id: "2", name: "Напитки")
            ]
            
            
            self.categoryToToppings = Dictionary(
                uniqueKeysWithValues: categories.map {
                    return ($0.id, $0)
                }
            )
            
            
            // MARK: error test
//            errorItems = CancellationError()
//            isLoadingItems = false
            
            
            self.items = [MenuItem(id: "0", name: "Плов Узбекский", price: 200, category: categories[0], imagePlaseholder: "PlovYzbeksky"),
                     MenuItem(id: "1", name: "Плов Чайханский", price: 250, category: categories[0], imagePlaseholder: "PlovChihanshy"),
                     MenuItem(id: "2", name: "Гуляш по-Восточному", price: 220, category: categories[0], imagePlaseholder: "Gulash"),
                     MenuItem(id: "3", name: "Ковурма Чучвара", price: 300, category: categories[0], imagePlaseholder: "Kovurma"),
                     
                     MenuItem(id: "4", name: "Шаурма Классическая", price: 250, category: categories[1], imagePlaseholder: "ShaurmaKlassic"),
                     MenuItem(id: "5", name: "Шаурма Сырная", price: 280, category: categories[1], imagePlaseholder: "ShaurmaCirnaa"),
                     MenuItem(id: "6", name: "Шаурма Чесночная", price: 290, category: categories[1], imagePlaseholder: "ShaurmaChectnochnaa"),
                     MenuItem(id: "7", name: "Шаурма в Пите", price: 300, category: categories[1], imagePlaseholder: "ShaurmaVPive"),
                     
                     MenuItem(id: "8", name: "Кола", price: 100, category: categories[2], imagePlaseholder: "Kola"),
                     MenuItem(id: "9", name: "Вода без газа", price: 50, category: categories[2], imagePlaseholder: "VodaBezGaza"),
                     MenuItem(id: "10", name: "Вода с газом", price: 100, category: categories[2], imagePlaseholder: "VodaCGazom"),
                     MenuItem(id: "11", name: "Айран", price: 100, category: categories[2], imagePlaseholder: "Airan"),
            ]
            
            
            self.slides = [
                .init(id: "0", imageName: "PromoMock1"),
                .init(id: "1", imageName: "PromoMock2"),
                .init(id: "2", imageName: "PromoMock3")
            ]
            
            self.gruppedItems = Dictionary(grouping: items, by: { $0.category.id })
            
            isLoadingItems = false
        }
    }
    
    func loadMenu() {
        guard !AppLaunchConfiguration.shouldUseMockMenu else {
            loadMockMenu()
            return
        }
        
        errorItems = nil
        isLoadingItems = true
        
        Task {
            do {
                let menu: MenuDTO = try await networkService.request(
                    endpoint: MenuEndpoint(),
                    requestDTO: MenuRequest()
                )
                let slides1: [PromoImageSlide] = menu.promos.map { .init(dto: $0) }
                let categories1: [MenuCategory] = menu.categories.map { .init(dto: $0) }.reversed()
                let categoryToToppings1 = Dictionary(
                    uniqueKeysWithValues: categories1.map {
                        return ($0.id, $0)
                    }
                )
                let fallbackCategory = try categories1.first(orThrow: CancellationError())
                let items1: [MenuItem] = menu.items.map { dto in
                        .init(
                            id: dto.id,
                            name: dto.name,
                            price: Double(dto.price),
                            category: categoryToToppings1[dto.category] ?? fallbackCategory,
                            imageURL: dto.image,
                            available: dto.availability,
                            cookingTime: dto.cookTime
                        )}.reversed()
                
                let gruppedItems1 = Dictionary(grouping: items1, by: { $0.category.id })
                
                
                await MainActor.run {
                    slides = slides1
                    categories = categories1
                    categoryToToppings = categoryToToppings1
                    items = items1
                    gruppedItems = gruppedItems1
                    isLoadingItems = false
                }
                
            } catch {
                await MainActor.run {
                    self.errorItems = error
                    isLoadingItems = false
                }
            }
        }
    }
    
    func getExtendentItem(item: MenuItem, compl: @escaping (Result<MenuItem, Error>) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            var it = item
            it.description = "Ням-ням"
            it.weight = 300
            
            if let ind = self.items.firstIndex(where: { $0.id == item.id }) {
                self.items[ind] = it
                self.gruppedItems = Dictionary(grouping: self.items, by: { $0.category.id })
                compl(.success(it))
            } else {
                compl(.failure(CancellationError()))
            }
        }
    }
    
    func getRealExtendentItem(item: MenuItem, compl: @escaping (Result<MenuItem, Error>) -> Void) {
        Task {
            do {
                let newItem: MenuExtentionItemDTO = try await networkService.request(
                    endpoint: MenuExtentionItemEndpoint(itemId: item.id),
                    requestDTO: MenuExtentionItemRequest()
                )
                if let ind = items.firstIndex(where: { $0.id == item.id }) {
                    await MainActor.run {
                        items[ind] = MenuItem(dto: newItem, category: item.category)
                        gruppedItems = Dictionary(grouping: items, by: { $0.category.id })
                        compl(.success(MenuItem(dto: newItem, category: item.category)))
                    }
                } else {
                    compl(.failure(CancellationError()))
                }
                
            } catch {
                compl(.failure(error))
            }
        }
    }
}
