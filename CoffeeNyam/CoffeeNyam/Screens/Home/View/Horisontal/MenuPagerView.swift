//
//  MenuPagerView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI

struct MenuPagerView: View {
    @StateObject var vm: MenuViewModel
    @State private var selectedIndex: Int = 0

    // Передай свою реальную репу сюда (Mock/Remote)
//    init(repo: MenuRepository) {
//        _vm = StateObject(wrappedValue: MenuViewModel(repo: repo))
//    }

    var body: some View {
        NavigationStack {
            ZStack {
                if vm.isLoading {
                    ProgressView().scaleEffect(1.2)
                } else if let err = vm.error {
                    VStack(spacing: 12) {
                        Text(err.localizedDescription).foregroundStyle(.red)
                        Button("Повторить") { vm.load() }
                    }
                } else {
                    content
                }
            }
            .navigationTitle("Меню")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear { vm.load() }
    }

    @ViewBuilder
    private var content: some View {
        let categories = vm.categories
        let grouped = Dictionary(grouping: vm.items, by: { $0.category.id })

        // 1) ВЫНОСИМ таб-бар в safeAreaInset (он прижимается сверху)
        ZStack {
            // 2) Контент на весь экран
            GeometryReader { geo in
                TabView(selection: $selectedIndex) {
                    ForEach(Array(categories.enumerated()), id: \.element.id) { idx, category in
                        MenuCategoryPage(
                            items: grouped[category.id] ?? [],
                            onAdd: { _ in }
                        )
                        .tag(idx)
                        .padding(.top, 8)
                        // 3) ЯВНАЯ ширина/высота — TabView получает полный размер,
                        //    а вложенный ScrollView — нормальную высоту для скролла
                        .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        // 4) Верхняя панель — отдельной вставкой, не влияет на расчёт высоты TabView
        .safeAreaInset(edge: .top) {
            CategoryTabBar(categories: categories, selectedIndex: $selectedIndex)
                .background(.ultraThinMaterial)
        }
    }
}
