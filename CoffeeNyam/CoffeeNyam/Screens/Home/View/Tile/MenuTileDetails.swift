//
//  MenuTileDetails.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 01.03.2026.
//

import SwiftUI

public struct MenuTileDetails: View {
    let item: MenuItem
    let close: () -> Void
    let addToCart: (MenuItem) -> Void
    
    @State var description: String? = nil
    @State var weight: Int? = nil

    let possibleToppings: [Topping]
    
    let toUpdate: (MenuItem, @escaping (Result<MenuItem, Error>) -> Void) -> Void
    
    var isSub: Bool = false

    @State private var selectedByCategory: Set<Int> = []
    @State private var selectedSize: Int = 0
    @State private var currentPrice: Double = 0
    @State private var isDescriptionExpanded: Bool = false
    @State private var didSetup: Bool = false
    
    
    @State private var startPoint = UnitPoint(x: -1, y: 0.5)
    @State private var endPoint = UnitPoint(x: 2, y: 0.5)
    
    private let gradient = Gradient(colors: [
        Color.gray.opacity(0.2),
        Color.gray.opacity(0.4),
        Color.gray.opacity(0.2)
    ])

    public var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        ProductHeroCard(
                            imageURL: item.imageURL,
                            plaseholderImage: item.imagePlaseholder
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 300)

                        VStack(alignment: .leading, spacing: 0) {
                            Text(item.name)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(Color.brandGreen)
                                .padding(.horizontal, 18)
                                .padding(.bottom, 10)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                DescriptionBlock(
                                    text: description,
                                    isExpanded: $isDescriptionExpanded,
                                    gradient: gradient,
                                    startPoint: $startPoint,
                                    endPoint: $endPoint
                                )
                                .padding(.horizontal, 18)
                                
                                WeightRow(
                                    grams: weight,
                                    gradient: gradient,
                                    startPoint: $startPoint,
                                    endPoint: $endPoint
                                )
                                .padding(.horizontal, 18)
                            }
                            .onAppear {
                                withAnimation(Animation.linear(duration: 0.7).repeatForever()) {
                                    startPoint = UnitPoint(x: 1, y: 0.5)
                                    endPoint = UnitPoint(x: 2, y: 0.5)
                                }
                            }
                            
                            Text("Добавить по вкусу")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(Color.brandGreen)
                                .padding(.horizontal, 18)
                                .padding(.top, 18)
                            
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
                        .padding(.horizontal, 10)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.bottom, 8)
            

            AddToCartFloatingButton(
                price: currentPrice,
                onTap: {
                    var result = item
                    result.toppings = collectSelectedToppings()

                    addToCart(result)
                    close()
                }
            )
            .padding(.trailing, 26)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            
            if isSub {
                BackButton(close: close)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .onAppear {
            if item.description == nil && item.weight == nil {
                toUpdate(item) { it in
                    switch it {
                    case .success(let newItem):
                        description = newItem.description ?? ""
                        weight = newItem.weight ?? 0
                    case .failure:
                        break
                    }
                }
            } else {
                description = item.description ?? ""
                weight = item.weight ?? 0
            }

            guard !didSetup else { return }
            didSetup = true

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
                    .resizable()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                CustomAsyncImage(urlString: imageURL, placeholder: plaseholderImage)
                    .padding(10)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 18)
            }
            .frame(height: 300)
            .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 8)
        }
    }

    private struct DescriptionBlock: View {
        let text: String?
        @Binding var isExpanded: Bool

        let gradient: Gradient
        @Binding var startPoint: UnitPoint
        @Binding var endPoint: UnitPoint

        @State private var isTruncated = false
        @State private var fullHeight: CGFloat = .zero
        @State private var limitedHeight: CGFloat = .zero

        private let minDescriptionHeight: CGFloat = 25
        private let descriptionFont = Font.system(size: 15)

        var body: some View {
            Group {
                if let text {
                    let normalizedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

                    if normalizedText.isEmpty {
                        Color.clear
                            .frame(height: minDescriptionHeight)
                    } else {
                        textView(normalizedText)
                            .frame(minHeight: minDescriptionHeight, alignment: .topLeading)
                    }
                } else {
                    shimer
                        .frame(width: 200, height: minDescriptionHeight)
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .onChange(of: text) {
                fullHeight = .zero
                limitedHeight = .zero
                isTruncated = false
            }
        }

        private var shimer: some View {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        gradient: gradient,
                        startPoint: startPoint,
                        endPoint: endPoint
                    )
                )
                .frame(maxWidth: .infinity)
        }

        private func textView(_ text: String) -> some View {
            VStack(alignment: .leading, spacing: 6) {
                Text(text)
                    .font(descriptionFont)
                    .foregroundStyle(Color.black.opacity(0.70))
                    .lineLimit(isExpanded ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(measurementLayer(text))

                if isTruncated {
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isExpanded.toggle()
                        }
                    } label: {
                        Text(isExpanded ? "Скрыть" : "Все описание")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.brandGreen)
                    }
                    .buttonStyle(.plain)
                }
            }
        }

        private func measurementLayer(_ text: String) -> some View {
            ZStack {
                Text(text)
                    .font(descriptionFont)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: LimitedHeightKey.self,
                                value: geo.size.height
                            )
                        }
                    )
                    .hidden()

                Text(text)
                    .font(descriptionFont)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: FullHeightKey.self,
                                value: geo.size.height
                            )
                        }
                    )
                    .hidden()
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

        private func updateTruncation() {
            guard fullHeight > 0, limitedHeight > 0 else { return }

            let newValue = fullHeight > limitedHeight + 1
            if newValue != isTruncated {
                isTruncated = newValue
            }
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
        let grams: Int?
//        @State private var showInfo = false
        
        let gradient: Gradient
        @Binding var startPoint: UnitPoint
        @Binding var endPoint: UnitPoint

        var body: some View {
            Group {
                if let grams = grams {
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text("\(grams)")
                                    .font(.system(size: 28, weight: .semibold))
                                    .foregroundStyle(Color.brandGreen)

//                                Button { showInfo.toggle() } label: {
//                                    Image(systemName: "exclamationmark.circle")
//                                        .font(.system(size: 18, weight: .semibold))
//                                        .foregroundStyle(Color.black.opacity(0.35))
//                                }
//                                .buttonStyle(.plain)
                            }

                            Text("грамм")
                                .font(.system(size: 15))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
//                    .alert("Информация", isPresented: $showInfo) {
//                        Button("Ок", role: .cancel) {}
//                    } message: {
//                        Text("Здесь можно показать КБЖУ / аллергенность / состав.")
//                    }
                } else {
                    shimer
                        .frame(width: 90, height: 60)
                }
            }
            // Чтобы нижний заголовок не прыгал при замене shimmer веса на реальный текст.
            .frame(minHeight: 60, alignment: .topLeading)
        }
        
        private var shimer: some View {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        gradient: gradient,
                        startPoint: startPoint,
                        endPoint: endPoint
                    )
                )
                .frame(maxWidth: .infinity)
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
