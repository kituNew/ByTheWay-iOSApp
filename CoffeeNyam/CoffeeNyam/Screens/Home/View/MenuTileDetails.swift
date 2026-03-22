//
//  MenuTileDetails.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import SwiftUI

//public struct MenuTileDetails: View {
//    let item: MenuItem
//    let close: () -> Void
//    let addToCart: (MenuItem) -> Void
//    /// Категория → список топпингов
//    let toppings: OrderedMap<ToppingCategory, [Topping]>
//
//    // Выбор: по категории храним индексы выбранных топпингов
//    @State private var selectedByCategory: [ToppingCategory: Set<Int>] = [:]
//    @State private var selectedSize: Int = 0
//    @State private var currentPrice: Double = 0
//
//    public var body: some View {
//        VStack(spacing: 0) {
//            // Фото товара
//            HeaderImage(item: item, currentPrice: $currentPrice)
//                .frame(height: 280)
//
//            // Контент
//            ScrollView {
//                VStack(spacing: 18) {
//                    if let sizes = item.sizes {
//                        SizesView(sizes: sizes, selection: $selectedSize, currentPrice: $currentPrice)
//                    }
//                    
//                    ForEach(toppings.keys, id: \.self) { category in
//                        SectionView(
//                            category: category,
//                            title: categoryName(category),
//                            items: toppings[category] ?? [],
//                            isSingleSelect: category.isSingleSelect,
//                            selection: Binding(
//                                get: { selectedByCategory[category] ?? [] },
//                                set: { selectedByCategory[category] = $0 }
//                            ),
//                            currentPrice: $currentPrice,
//                            withMilk: item.withMilk
//                        )
//                    }
//                    
//                    Spacer()
//                        .frame(height: 50)
//                }
//                .padding(.top, 14)
//                .background(Color.white)
//            }
//        }
//        .overlay(
//            HStack(spacing: 12) {
//                Button("Закрыть", action: close)
//                    .buttonStyle(SecondaryCapsuleStyle())
//                Button("Добавить") {
//                    var result = item
//                    result.toppings = collectSelectedToppings()
//                    if let sizes = result.sizes {
//                        result.size = sizes[selectedSize]
//                    }
//                    addToCart(result)
//                    close()
//                }
//                .buttonStyle(PrimaryCapsuleStyle())
//            }
//            .padding(.horizontal, 18)
//            .padding(.bottom, 16)
//            , alignment: .bottom)
//        .ignoresSafeArea(edges: .top)
//        .onAppear {
//            for (cat, arr) in toppings where selectedByCategory[cat] == nil {
//                selectedByCategory[cat] = defaultSelection(for: cat, count: arr.count)
//            }
//            if !item.toppings.isEmpty {
//                for (cat, arr) in toppings {
//                    if arr.contains(where: item.toppings.contains) {
//                        let items_: [Topping] = item.toppings.filter { arr.contains($0) }
//                        for i in items_ {
//                            currentPrice += i.price
//                        }
//                        selectedByCategory[cat] = Set(items_.map { arr.firstIndex(of: $0) ?? 0 })
//                    }
//                }
//            }
//            currentPrice += item.price
//            if let size = item.size, let sizes = item.sizes {
//                selectedSize = sizes.firstIndex(of: size) ?? 0
//                currentPrice += size.extraPrice
//            }
//        }
//    }
//    
//    private struct SizesView: View {
//        let sizes: [MenuItemSize]
//        @Binding var selection: Int
//        @Binding var currentPrice: Double
//        
//        var body: some View {
//            HStack(spacing: 12) {
//                ForEach(Array(sizes.enumerated()), id: \.offset) { idx, t in
//                    ChoiceSize(size: t, isOn: selection == idx, selection: sizes[selection])
//                    .onTapGesture {
//                        currentPrice += t.extraPrice - sizes[selection].extraPrice
//                        selection = idx
//                    }
//                }
//            }
//            .padding()
//            .padding(.horizontal, 10)
//        }
//        
//        private struct ChoiceSize: View {
//            var size: MenuItemSize
//            var isOn: Bool
//            var selection: MenuItemSize
//            
//            var realMoney: String {
//                let money = Int(size.extraPrice - selection.extraPrice)
//                if money < 0 {
//                    return String(money) + " RUB"
//                } else {
//                    return "+" + String(money) + " RUB"
//                }
//            }
//            
//            var body: some View {
//                VStack(spacing: 8) {
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 14)
//                            .fill(Color(UIColor.tertiarySystemBackground))
//                        Text(size.name)
//                            .font(.largeTitle)
//                            .lineLimit(2)
//                            .frame(width: 90, height: 50)
//                    }
//                    .frame(width: 84, height: 64)
//                    
//                    Text(String(size.volume)+" мл")
//                        .font(.footnote)
//                        .foregroundColor(.secondary)
//                        .lineLimit(1)
//                    
//                    Text(realMoney)
//                         .font(.footnote)
//                         .foregroundColor(.secondary)
//                         .lineLimit(1)
//                }
//                .padding(.vertical, 10)
//                .padding(.horizontal, 12)
//                .background(
//                    RoundedRectangle(cornerRadius: 16)
//                        .fill(isOn ? Color.accentColor.opacity(0.15) : Color(UIColor.secondarySystemBackground))
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16)
//                        .stroke(isOn ? Color.accentColor : Color.black.opacity(0.08), lineWidth: isOn ? 1.5 : 1)
//                )
//            }
//        }
//    }
//
//    // MARK: - Layout helpers (instance)
//
//    private func categoryOrderIndex(_ c: ToppingCategory) -> Int {
//        if let idx: Int = reflectNumber(c, keys: ["order", "priority", "sortIndex"]) {
//            return idx
//        }
//        return categoryName(c).hashValue
//    }
//
//    private func defaultSelection(for category: ToppingCategory, count: Int) -> Set<Int> {
//        category.isSingleSelect ? [] : []
//    }
//
//    private func collectSelectedToppings() -> [Topping] {
//        var result: [Topping] = []
//        for (category, list) in toppings {
//            let set = selectedByCategory[category] ?? []
//            for i in set.sorted() where list.indices.contains(i) {
//                if category.isSingleSelect && i == 0 {
//                    if category.name == "Молоко" && !item.withMilk {
//                        result.append(list[i])
//                    }
//                } else {
//                    result.append(list[i])
//                }
//            }
//        }
//        return result
//    }
//
//    // MARK: - Nested subviews / styles / shapes
//
//    private struct SectionView: View {
//        let category: ToppingCategory
//        let title: String
//        let items: [Topping]
//        @State var isSingleSelect: Bool
//        @Binding var selection: Set<Int>
//        @Binding var currentPrice: Double
//        let withMilk: Bool
//
//        var body: some View {
//            VStack(alignment: .leading, spacing: 12) {
//                Text(title)
//                    .font(.system(size: 22, weight: .semibold))
//                    .frame(maxWidth: .infinity, alignment: .leading)
//                    .padding(.horizontal, 18)
//
//                LazyVGrid(columns: gridColumns, spacing: 12) {
//                    ForEach(Array(items.enumerated()), id: \.offset) { idx, t in
//                        ChoiceTile(
//                            isOn: selection.contains(idx),
//                            title: t.name,
//                            subtitle: "+" + String(Int(t.price)) + " RUB",
//                            systemImage: t.placeholderImage,//iconName(for: category, topping: t)
//                            imageColor: t.placeholderColor
//                        )
//                        .onTapGesture {
//                            if isSingleSelect {
//                                currentPrice += t.price - items[selection.first ?? 0].price
//                                selection = [idx]
//                            } else {
//                                if selection.contains(idx) {
//                                    currentPrice -= t.price
//                                    selection.remove(idx)
//                                } else {
//                                    currentPrice += t.price
//                                    selection.insert(idx)
//                                }
//                            }
//                        }
//                        .onAppear {
//                            if isSingleSelect, selection.isEmpty {
//                                selection = [0]
//                            }
//                        }
//                    }
//                }
//                .padding(.horizontal, 18)
//            }
//            .padding(.vertical, 8)
//            .onAppear {
//                if category.name == "Молоко", !withMilk {
//                    isSingleSelect = false
//                }
//            }
//        }
//
//        private var gridColumns: [GridItem] {
//            [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
//        }
//    }
//
//    private struct HeaderImage: View {
//        let item: MenuItem
//        @Binding var currentPrice: Double
//        
//        var body: some View {
//            ZStack {
//                if let url = URL(string: item.baseImageURL) {
//                    AsyncImage(url: url, transaction: .init(animation: .easeInOut)) { phase in
//                        switch phase {
//                        case .empty:
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 18)
//                                    .fill(Color.secondary.opacity(0.08))
//                                ProgressView()
//                            }
//                        case .success(let image):
//                            image
//                                .resizable()
//                                .scaledToFill()
//                        case .failure:
//                            placeholder
//                        @unknown default:
//                            placeholder
//                        }
//                    }
//                } else {
//                    placeholder
//                }
//                
//                
//                LinearGradient(
//                    colors: [.black.opacity(0.0), .black.opacity(0.55)],
//                    startPoint: .top,
//                    endPoint: .bottom
//                )
//                
//                HStack {
//                    Text(item.name)
//                        .font(.largeTitle)
//                        .frame(maxHeight: .infinity, alignment: .bottom)
//                        .padding()
//                    
//                    Text(String(Int(currentPrice)))
//                        .font(.largeTitle)
//                        .frame(maxHeight: .infinity, alignment: .bottom)
//                        .padding()
//                }
//            }
//            .clipped()
//        }
//        
//        private var placeholder: some View {
//            ZStack {
//                RoundedRectangle(cornerRadius: 18)
//                    .fill(Color.secondary.opacity(0.08))
//                Image(systemName: "cup.and.saucer.fill")
//                    .font(.largeTitle)
//                    .foregroundStyle(.secondary.opacity(0.5))
//            }
//        }
//    }
//
//    private struct ChoiceTile: View {
//        let isOn: Bool
//        let title: String
//        let subtitle: String
//        let systemImage: String?
//        let imageColor: (Int, Int, Int)
//
//        var body: some View {
//            VStack(spacing: 8) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 14)
//                        .fill(Color(UIColor.tertiarySystemBackground))
//                    if let image = systemImage {
//                        Image(systemName: image)
//                            .font(.system(size: 30, weight: .semibold))
//                            .opacity(0.95)
//                            .foregroundStyle(
//                                Color(
//                                    red:   Double(imageColor.0) / 255.0,
//                                    green: Double(imageColor.1) / 255.0,
//                                    blue:  Double(imageColor.2) / 255.0
//                                )
//                            )
//                    } else {
//                        placeholder
//                    }
//                }
//                .frame(width: 84, height: 64)
//
//                Text(title)
//                    .font(.subheadline)
//                    .lineLimit(2)
//                    .frame(width: 90, height: 50)
//                Text(subtitle)
//                    .font(.footnote)
//                    .foregroundColor(.secondary)
//                    .lineLimit(1)
//            }
//            .padding(.vertical, 10)
//            .padding(.horizontal, 12)
//            .background(
//                RoundedRectangle(cornerRadius: 16)
//                    .fill(isOn ? Color.accentColor.opacity(0.15) : Color(UIColor.secondarySystemBackground))
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(isOn ? Color.accentColor : Color.black.opacity(0.08), lineWidth: isOn ? 1.5 : 1)
//            )
//        }
//        
//        var placeholder: some View {
//            Image(systemName: "questionmark.circle.fill")
//                .font(.system(size: 30, weight: .semibold))
//                .opacity(0.95)
//                .foregroundStyle(
//                    Color(
//                        red:   Double(imageColor.0) / 255.0,
//                        green: Double(imageColor.1) / 255.0,
//                        blue:  Double(imageColor.2) / 255.0
//                    )
//                )
//        }
//    }
//
//    private struct ToggleRow: View {
//        let title: String
//        @Binding var isOn: Bool
//
//        init(title: String, isOn: Binding<Bool>) {
//            self.title = title
//            self._isOn = isOn
//        }
//
//        var body: some View {
//            HStack {
//                Text(title)
//                    .font(.body)
//                Spacer()
//                Toggle("", isOn: $isOn)
//                    .labelsHidden()
//            }
//            .padding(14)
//            .background(
//                RoundedRectangle(cornerRadius: 16)
//                    .fill(Color(UIColor.secondarySystemBackground))
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
//            )
//        }
//    }
//
//    private struct PrimaryCapsuleStyle: ButtonStyle {
//        func makeBody(configuration: Configuration) -> some View {
//            configuration.label
//                .font(.headline)
//                .frame(maxWidth: .infinity, minHeight: 48)
//                .background(
//                    Capsule()
//                        .fill(Color.accentColor.opacity(configuration.isPressed ? 0.8 : 1.0))
//                )
//                .foregroundStyle(.white)
//                .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
//                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
//        }
//    }
//
//    private struct SecondaryCapsuleStyle: ButtonStyle {
//        func makeBody(configuration: Configuration) -> some View {
//            configuration.label
//                .font(.headline)
//                .frame(maxWidth: .infinity, minHeight: 48)
//                .background(
//                    Capsule()
//                        .fill(Color(UIColor.secondarySystemBackground))
//                )
//                .overlay(
//                    Capsule()
//                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
//                )
//                .foregroundStyle(.primary)
//                .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
//                .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
//        }
//    }
//
//    private struct RoundedCorner: Shape {
//        var radius: CGFloat = .infinity
//        var corners: UIRectCorner = .allCorners
//        func path(in rect: CGRect) -> Path {
//            let path = UIBezierPath(
//                roundedRect: rect,
//                byRoundingCorners: corners,
//                cornerRadii: CGSize(width: radius, height: radius)
//            )
//            return Path(path.cgPath)
//        }
//    }
//}
//
//// ===== Shared helpers (file-level, НЕ структуры) =====
//
//fileprivate func categoryName(_ category: ToppingCategory) -> String {
//    if let name = reflectString(category, keys: ["name", "title", "label"]) { return name }
//    return String(describing: category)
//}
//
//fileprivate func toppingName(_ topping: Topping) -> String {
//    if let name = reflectString(topping, keys: ["name", "title", "label"]) { return name }
//    return String(describing: topping)
//}
//
//fileprivate func toppingPrice(_ topping: Topping) -> String? {
//    if let p: String = reflectNumericString(topping, keys: ["priceText", "formattedPrice"]) { return p }
//    if let v: Double = reflectNumber(topping, keys: ["price", "cost", "amount"]) {
//        return currency(v)
//    }
//    if let v: Int = reflectNumber(topping, keys: ["priceCents", "amountCents"]) {
//        return currency(Double(v) / 100.0)
//    }
//    return nil
//}
//
//fileprivate func iconName(for category: ToppingCategory, topping: Topping) -> String {
//    if let s = reflectString(topping, keys: ["icon", "systemImage", "sfSymbol"]), !s.isEmpty { return s }
//    let cat = categoryName(category).lowercased()
//    if cat.contains("syrup") { return "drop.fill" }
//    if cat.contains("temperature") { return "thermometer" }
//    if cat.contains("milk") || cat.contains("regular") { return "cup.and.saucer.fill" }
//    if cat.contains("foam") { return "cloud.fill" }
//    return "circle.fill"
//}
//
//fileprivate func currency(_ value: Double) -> String {
//    let f = NumberFormatter()
//    f.numberStyle = .currency
//    return f.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
//}
//
//// Reflection utilities
//fileprivate func reflectString<T>(_ value: T, keys: [String]) -> String? {
//    let m = Mirror(reflecting: value)
//    for child in m.children {
//        if let label = child.label, keys.contains(label), let str = child.value as? String {
//            return str
//        }
//    }
//    return nil
//}
//
//fileprivate func reflectNumericString<T>(_ value: T, keys: [String]) -> String? {
//    let m = Mirror(reflecting: value)
//    for child in m.children {
//        if let label = child.label, keys.contains(label), let str = child.value as? String {
//            return str
//        }
//    }
//    return nil
//}
//
//fileprivate func reflectNumber<T, N: BinaryInteger>(_ value: T, keys: [String]) -> N? {
//    let m = Mirror(reflecting: value)
//    for child in m.children {
//        if let label = child.label, keys.contains(label) {
//            if let v = child.value as? N { return v }
//            if let v = child.value as? Int { return N(v) }
//            if let v = child.value as? Int64 { return N(v) }
//            if let v = child.value as? UInt { return N(v) }
//        }
//    }
//    return nil
//}
//
//fileprivate func reflectNumber<T>(_ value: T, keys: [String]) -> Double? {
//    let m = Mirror(reflecting: value)
//    for child in m.children {
//        if let label = child.label, keys.contains(label) {
//            if let v = child.value as? Double { return v }
//            if let v = child.value as? Float { return Double(v) }
//            if let v = child.value as? CGFloat { return Double(v) }
//        }
//    }
//    return nil
//}
