//
//  MenuTileDetailsNew.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 01.03.2026.
//

import SwiftUI

public struct MenuTileDetailsNew: View {
    let item: MenuItem
    let close: () -> Void
    let addToCart: (MenuItem) -> Void

    let possibleToppings: [Topping]
    
    var isSub: Bool = false

    @State private var selectedByCategory: Set<Int> = []
    @State private var selectedSize: Int = 0
    @State private var currentPrice: Double = 0
    @State private var isDescriptionExpanded: Bool = false
    @State private var didSetup: Bool = false

    public var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        ProductHeroCard(
                            imageURL: item.imageURL,
                            plaseholderImage: item.imagePlaseholder
                        )

                        Text(item.name)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(Color.brandGreen)
                            .padding(.horizontal, 18)

                        DescriptionBlock(
                            text: item.description,
                            isExpanded: $isDescriptionExpanded
                        )
                        .padding(.horizontal, 18)

                        WeightRow(grams: item.weight)
                            .padding(.horizontal, 18)

                        Text("Добавить по вкусу")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(Color.brandGreen)
                            .padding(.horizontal, 18)
                            .padding(.top, 6)

                        if !possibleToppings.isEmpty {
                            ToppingsGrid(
                                title: nil,
                                items: possibleToppings,
                                selection: $selectedByCategory
                            )
                            .padding(.horizontal, 18)
                        }

                        Spacer().frame(height: 96)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
            

            AddToCartFloatingButton(
                price: currentPrice,
                onTap: {
                    var result = item
                    result.toppings = collectSelectedToppings()

                    if let sizes = result.sizes, sizes.indices.contains(selectedSize) {
                        result.size = sizes[selectedSize]
                    }

                    addToCart(result)
                    close()
                }
            )
            .padding(.trailing, 26)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            
            if isSub {
                Button {
                    close()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(Color.brandGreen))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .onAppear {
            guard !didSetup else { return }
            didSetup = true

//            if let size = item.size, let sizes = item.sizes {
//                selectedSize = sizes.firstIndex(of: size) ?? 0
//            } else {
//                selectedSize = 0
//            }

            if !item.toppings.isEmpty, !possibleToppings.isEmpty {
                let indices = item.toppings.compactMap { t in
                    possibleToppings.firstIndex(of: t)
                }
                selectedByCategory = Set(indices)
            } else {
                selectedByCategory = []
            }

            recalculateCurrentPrice()
        }
        .onChange(of: selectionFingerprint) {
            recalculateCurrentPrice()
        }
    }

    private func recalculateCurrentPrice() {
        var total = item.price

        if let sizes = item.sizes, sizes.indices.contains(selectedSize) {
            total += sizes[selectedSize].extraPrice
        }

        total += collectSelectedToppings().reduce(0) { $0 + $1.price }
        currentPrice = total
    }

    private var selectionFingerprint: String {
        let sel = selectedByCategory.sorted().map(String.init).joined(separator: ",")
        return "sel=\(sel)|size=\(selectedSize)"
    }

    private func collectSelectedToppings() -> [Topping] {
        guard !possibleToppings.isEmpty else { return [] }
        return selectedByCategory
            .sorted()
            .compactMap { idx in
                possibleToppings.indices.contains(idx) ? possibleToppings[idx] : nil
            }
    }

    // MARK: - UI blocks

    private struct DragIndicator: View {
        var body: some View {
            Capsule().fill(Color.black.opacity(0.18)).frame(width: 44, height: 5)
        }
    }

    private struct ProductHeroCard: View {
        let imageURL: String
        let plaseholderImage: String

        var body: some View {
            ZStack(alignment: .top) {
                Image("Ornament")
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                CustomAsyncImage(urlString: imageURL, placeholder: plaseholderImage)
                    .padding(10)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
            }
            .frame(height: 290)
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 8)
        }
    }

    private struct DescriptionBlock: View {
        let text: String
        @Binding var isExpanded: Bool

        @State private var isTruncated = false
        @State private var fullHeight: CGFloat = .zero
        @State private var limitedHeight: CGFloat = .zero

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                if !text.isEmpty {
                    Text(text)
                        .font(.system(size: 15))
                        .foregroundStyle(Color.black.opacity(0.70))
                        .lineLimit(isExpanded ? nil : 3)
                        .background(measurementLayer)
                }

                if isTruncated {
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) { isExpanded.toggle() }
                    } label: {
                        Text(isExpanded ? "Скрыть" : "Все описание")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.brandGreen)
                    }
                    .buttonStyle(.plain)
                }
            }
            .onPreferenceChange(FullHeightKey.self) { h in
                fullHeight = h
                updateTruncation()
            }
            .onPreferenceChange(LimitedHeightKey.self) { h in
                limitedHeight = h
                updateTruncation()
            }
        }

        private var measurementLayer: some View {
            ZStack {
                Text(text)
                    .font(.system(size: 15))
                    .lineLimit(3)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(key: LimitedHeightKey.self, value: geo.size.height)
                        }
                    )
                    .hidden()

                Text(text)
                    .font(.system(size: 15))
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(key: FullHeightKey.self, value: geo.size.height)
                        }
                    )
                    .hidden()
            }
        }

        private func updateTruncation() {
            let newValue = fullHeight > limitedHeight + 1
            if newValue != isTruncated { isTruncated = newValue }
        }
    }

    private struct FullHeightKey: PreferenceKey {
        static var defaultValue: CGFloat = .zero
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
    }

    private struct LimitedHeightKey: PreferenceKey {
        static var defaultValue: CGFloat = .zero
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
    }

    private struct WeightRow: View {
        let grams: Int
        @State private var showInfo = false

        var body: some View {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("\(grams)")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(Color.brandGreen)

                        Button { showInfo.toggle() } label: {
                            Image(systemName: "exclamationmark.circle")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.black.opacity(0.35))
                        }
                        .buttonStyle(.plain)
                    }

                    Text("грамм")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .alert("Информация", isPresented: $showInfo) {
                Button("Ок", role: .cancel) {}
            } message: {
                Text("Здесь можно показать КБЖУ / аллергенность / состав.")
            }
        }
    }

    private struct ToppingsGrid: View {
        let title: String?
        let items: [Topping]
        @Binding var selection: Set<Int>

        private var gridColumns: [GridItem] {
            [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                if let title {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                }

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(Array(items.enumerated()), id: \.offset) { idx, t in
                        ToppingTile(
                            isOn: selection.contains(idx),
                            title: t.name,
                            price: Int(t.price),
                            imageURL: t.imageURL,
                            plaseholderImage: t.placeholderImage
                        )
                        .onTapGesture {
                            if selection.contains(idx) {
                                selection.remove(idx)
                            } else {
                                selection.insert(idx)
                            }
                        }
                    }
                }
            }
        }
    }

    private struct ToppingTile: View {
        let isOn: Bool
        let title: String
        let price: Int
        let imageURL: String?
        let plaseholderImage: String?

        var body: some View {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.6))

                    if let imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url, transaction: .init(animation: .easeInOut)) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable().scaledToFit().padding(6)
                            case .empty:
                                ProgressView().scaleEffect(0.9)
                            default:
                                fallbackIcon
                            }
                        }
                    } else if let plaseholderImage = plaseholderImage {
                        Image(plaseholderImage)
                            .resizable()
                            .scaledToFit()
                            .padding(6)
                    } else {
                        fallbackIcon
                    }
                }
                .frame(height: 64)

                Text(title)
                    .font(.system(size: 14))
                    .foregroundStyle(.primary.opacity(0.82))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(height: 34)

                Text("\(price)₽")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.brandGreen)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 10)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isOn ? Color.brandGreen : Color.black.opacity(0.08),
                            lineWidth: isOn ? 1.6 : 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        }

        private var fallbackIcon: some View {
            Image(systemName: "leaf")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.25))
        }
    }

    private struct AddToCartFloatingButton: View {
        let price: Double
        let onTap: () -> Void

        var body: some View {
            Button(action: onTap) {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                    Text("\(Int(price)) ₽")
                        .font(.system(size: 18, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.brandGreen)
                )
                .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 10)
            }
            .buttonStyle(.plain)
        }
    }
}
