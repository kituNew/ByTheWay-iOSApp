//
//  MenuPagerViewVertical.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI

private struct SectionHeadersPreferenceKey: PreferenceKey {
    static var defaultValue: [Int: CGFloat] = [:]
    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

private struct RowHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        let h = nextValue()
        if h > 0 { value = h }
    }
}

struct CoffeeshopPagerViewVertical: View {
    @StateObject var vm: MenuViewModel
    @EnvironmentObject var coordinator: Coordinator
    @State private var activeCategoryID: Int? = nil
    @State private var rowHeight: CGFloat = 0
    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    @Binding var itemsCart: [MenuItem: Int]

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

        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(categories, id: \.id) { category in
                        sectionHeader(category: category)
                        grid(for: grouped[category.id] ?? [])
                    }
                    Spacer(minLength: 32)
                }
                .onPreferenceChange(SectionHeadersPreferenceKey.self) { positions in
                    updateActiveCategory(using: positions)
                }
            }
            .onPreferenceChange(RowHeightPreferenceKey.self) { h in
                if h > 0, abs(rowHeight - h) > 0.5 { rowHeight = h }
            }
            .transaction { $0.animation = nil }
            .coordinateSpace(name: "MenuScrollSpace")
            .safeAreaInset(edge: .top) {
                CategoryTabBarVertical(
                    categories: categories,
                    activeID: activeCategoryID
                ) { id in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        proxy.scrollTo(headerID(for: id), anchor: .top)
                    }
                }
                .background(.ultraThinMaterial)
            }
            .onAppear {
                if activeCategoryID == nil { activeCategoryID = vm.categories.first?.id }
                if let firstID = vm.categories.first?.id {
                    DispatchQueue.main.async {
                        withAnimation(nil) {
                            proxy.scrollTo(headerID(for: firstID), anchor: .top)
                        }
                    }
                }
            }
        }
        .onChange(of: vm.categories.count) { _, _ in
            if activeCategoryID == nil { activeCategoryID = vm.categories.first?.id }
        }
    }


    private func grid(for items: [MenuItem]) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items, id: \.id) { item in
                MenuItemTile(item: item, onAdd: { item in
                    coordinator.presentedSheet = .menuTileDetails(tile: item)
                }, addToCart: addToCart, itemCart: itemCart, itemsCart: $itemsCart)
                    .aspectRatio(1, contentMode: .fit)
                    .background(
                        GeometryReader { g in
                            Color.clear.preference(
                                key: RowHeightPreferenceKey.self,
                                value: g.size.height
                            )
                        }
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }


    private func headerID(for categoryID: Int) -> String { "HEADER_\(categoryID)" }

    @ViewBuilder
    private func sectionHeader(category: MenuCategory) -> some View {
        Text(category.name)
            .font(.title3.weight(.semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.background)
            .id(headerID(for: category.id))
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: SectionHeadersPreferenceKey.self,
                        value: [category.id: geo.frame(in: .named("MenuScrollSpace")).minY]
                    )
                }
            )
    }

    private func updateActiveCategory(using positions: [Int: CGFloat]) {
        guard !positions.isEmpty else { return }

        let baseTrigger: CGFloat = 10
        let rowSpacing: CGFloat = 12

        if let lastID = vm.categories.last?.id,
           let lastY = positions[lastID],
           Int(ceil(Double(vm.items.filter { $0.category.id == lastID }.count) / 2.0)) < 3
        {
            let itemsInLast = vm.items.filter { $0.category.id == lastID }.count
            let rowsInLast = max(1, Int(ceil(Double(itemsInLast) / 2.0))) // 2 плитки в ряд
            
            var effectiveRows: CGFloat = 0
            
            switch rowsInLast {
            case 1:
                effectiveRows = 2
            case 2:
                effectiveRows = 1.25
            default:
                break
            }

            let rowH = max(rowHeight, 172)
            let adaptiveTrigger = baseTrigger
                                + effectiveRows * rowH
                                + max(0, effectiveRows - 1) * rowSpacing
            

            if lastY <= adaptiveTrigger {
                if activeCategoryID != lastID { withAnimation(nil) { activeCategoryID = lastID } }
                return
            }
        }

        if let hit = positions
            .filter({ $0.value <= baseTrigger })
            .max(by: { $0.value < $1.value })?
            .key
        {
            if activeCategoryID != hit { withAnimation(nil) { activeCategoryID = hit } }
            return
        }

        if let nearest = positions
            .min(by: { abs($0.value - baseTrigger) < abs($1.value - baseTrigger) })?
            .key
        {
            if activeCategoryID != nearest { withAnimation(nil) { activeCategoryID = nearest } }
        }
    }
}
