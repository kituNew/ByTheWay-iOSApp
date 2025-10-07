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


struct MenuPagerViewVertical: View {
    @StateObject var vm: MenuViewModel
    @State private var activeCategoryID: Int? = nil
    @State private var viewportHeight: CGFloat = 0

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
                        LazyVStack(spacing: 12) {
                            ForEach(grouped[category.id] ?? [], id: \.id) { item in
                                MenuItemRow(item: item) { _ in }
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.bottom, 24)
                    }
                    Spacer(minLength: 32)
                }
                .onPreferenceChange(SectionHeadersPreferenceKey.self) { positions in
                    updateActiveCategory(using: positions)
                }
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
        let triggerY: CGFloat = 10

        if let hit = positions
            .filter({ $0.value <= triggerY })
            .max(by: { $0.value < $1.value })?
            .key
        {
            if activeCategoryID != hit { withAnimation(nil) { activeCategoryID = hit } }
            return
        }

        if let nearest = positions
            .min(by: { abs($0.value - triggerY) < abs($1.value - triggerY) })?
            .key
        {
            if activeCategoryID != nearest { withAnimation(nil) { activeCategoryID = nearest } }
        }
    }

}
