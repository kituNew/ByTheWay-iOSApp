//
//  CoffeeshopPagerViewVertical.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI
import Combine
import UIKit

// MARK: - Preference Keys

private struct RowHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        let h = nextValue()
        if h > 0 { value = h }
    }
}

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

private struct HeaderBoundsKey: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] = [:]
    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

// MARK: - View

struct CoffeeshopPagerViewVertical: View {
    @StateObject var vm: MenuViewModel
    @EnvironmentObject var coordinator: Coordinator

    @State private var activeCategoryID: Int? = nil
    @State private var rowHeight: CGFloat = 0

    // Collapse: 0 = promo open, 1 = hidden
    @State private var collapseProgress: CGFloat = 0
    @State private var targetProgress: CGFloat = 0
    @State private var promoHeightMeasured: CGFloat = 0

    // Guards
    @State private var isProgrammaticScroll: Bool = false
    @State private var allowAutoOpenAtTopOnly: Bool = false

    // Offset / velocity
    @State private var lastAcceptedY: CGFloat = .infinity
    @State private var lastY: CGFloat = .infinity
    @State private var lastTime: TimeInterval = 0
    @State private var currentVelocity: CGFloat = 0           // pt/s
    @State private var currentY: CGFloat = 0

    // 120Hz ticker for EMA smoothing
    private let ticker = Timer.publish(every: 1.0/120.0, on: .main, in: .common).autoconnect()

    // Tuning
    private let tabBarHeight: CGFloat = 48
    private let yDeadzone: CGFloat = 0.7
    private let topTolerance: CGFloat = 1.0
    private let snapLo: CGFloat = 0.04
    private let snapHi: CGFloat = 0.96
    private let scrollAnim: Double = 0.22

    // EMA params
    private let emaFast: CGFloat = 0.35
    private let emaSlow: CGFloat = 0.12
    private let slowVelThreshold: CGFloat = 20 // pt/s
    private let minStepFast: CGFloat = 0.003
    private let minStepSlow: CGFloat = 0.02

    // Edge stickiness
    private let stickZone: CGFloat = 0.015
    private let escapeDelta: CGFloat = 0.035

    // Fast-flick upward gate
    private let fastVelUpThreshold: CGFloat = 800
    private let releaseOpenNearTop: CGFloat = 24

    // Per-tick rate limit for progress
    private let maxDeltaOpenPerTick: CGFloat = 0.05   // 1 -> 0
    private let maxDeltaClosePerTick: CGFloat = 0.08  // 0 -> 1

    // Pixel grid quantization
    private let screenScale: CGFloat = UIScreen.main.scale

    // Quantized visible promo height (prevents subpixel jitter)
    private var visiblePromoHeight: CGFloat {
        let raw = promoHeightMeasured * max(0, min(1, 1 - collapseProgress))
        let q = (raw * screenScale).rounded() / screenScale
        return max(0, q)
    }

    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    @Binding var itemsCart: [MenuItem: Int]

    var body: some View {
        NavigationStack {
            content
        }
        .onAppear { vm.load() }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        let categories = vm.categories
        let grouped = Dictionary(grouping: vm.items, by: { $0.category.id })

        ScrollViewReader { proxy in
            ZStack(alignment: .top) {

                // MAIN SCROLL — content padded only by TabBar height.
                ScrollView {
                    measuringAnchor

                    VStack(spacing: 0) {
                        Spacer(minLength: promoHeightMeasured)
                        ForEach(categories, id: \.id) { category in
                            sectionHeader(category: category)
                            grid(for: grouped[category.id] ?? [])
                        }
                        Spacer(minLength: 32)
                    }
                }
                .padding(.top, tabBarHeight) // фикс — не меняем паддинг динамически
                .transaction { $0.animation = nil }
                .coordinateSpace(name: "MenuScrollSpace")
                .overlayPreferenceValue(HeaderBoundsKey.self) { anchors in
                    GeometryReader { proxyGeom in
                        let positions: [Int: CGFloat] = anchors.mapValues { proxyGeom[$0].minY }
                        Color.clear
                            .onAppear { updateActiveCategory(using: positions) }
                            .onChange(of: positions) { _, new in
                                updateActiveCategory(using: new)
                            }
                    }
                }
                .onPreferenceChange(RowHeightPreferenceKey.self) { h in
                    if h > 0, abs(rowHeight - h) > 0.5 { rowHeight = h }
                }

                // PROMO layer — independent from scroll layout
                CollapsiblePromoStrip(collapseProgress: collapseProgress) { h in
                    if h > 0 { promoHeightMeasured = h }
                }
                .frame(height: visiblePromoHeight, alignment: .top)
                .clipped()
                .background(.ultraThinMaterial)

                // TAB BAR layer — pinned under promo via offset
                CategoryTabBarVertical(
                    categories: categories,
                    activeID: activeCategoryID
                ) { id in
                    isProgrammaticScroll = true

                    let wasPromoOpen = visiblePromoHeight > 0.5
                    allowAutoOpenAtTopOnly = (id == categories.first?.id)

                    // Заморозим текущую цель, чтобы EMA не «ползла» во время программного скролла

                    withAnimation(.easeInOut(duration: scrollAnim)) {
                        proxy.scrollTo(headerID(for: id), anchor: .top)
                    }

                    resetVelocityAnchors()

                    // После завершения программного скролла — СГЛАЖЁННО сворачиваем HScroll
                    DispatchQueue.main.asyncAfter(deadline: .now() + scrollAnim + 0.02) {
                        if wasPromoOpen {
                            // Плавно: только цель, без прямого выставления прогресса
                            targetProgress = 1
                            // Небольшой «пинок», чтобы EMA взяла быструю константу и закрылась без рывков
                            currentVelocity = 1000 // pt/s
                        }
                        isProgrammaticScroll = false
                    }

                }
                .frame(height: tabBarHeight)
                .background(.ultraThinMaterial)
                .offset(y: visiblePromoHeight) // аккуратно и плавно
                .transaction { $0.animation = nil } // никаких implicit anims для таббара
            }
            .onReceive(ticker) { _ in tickEMA() }
            .onAppear {
                if activeCategoryID == nil { activeCategoryID = categories.first?.id }
                if let firstID = categories.first?.id {
                    DispatchQueue.main.async {
                        withoutAnimation { targetProgress = 0; collapseProgress = 0 } // открыть для измерения
                        proxy.scrollTo(headerID(for: firstID), anchor: .top)
                    }
                }
            }
        }
    }

    private func resetVelocityAnchors() {
        lastAcceptedY = .infinity
        lastY = .infinity
        lastTime = 0
        currentVelocity = 0
        currentY = 0
    }

    // MARK: - EMA smoothing step

    private func tickEMA() {
        let v = currentVelocity
        let speed = abs(v)
        let alphaBase = (speed < slowVelThreshold) ? emaSlow : emaFast
        var goal = targetProgress

        // Stickiness near edges
        if collapseProgress <= stickZone && goal < (stickZone + escapeDelta) {
            goal = 0
        } else if collapseProgress >= (1 - stickZone) && goal > (1 - stickZone - escapeDelta) {
            goal = 1
        }

        var next = collapseProgress + alphaBase * (goal - collapseProgress)

        // Per-tick rate limit
        let delta = next - collapseProgress
        if delta < 0 { // opening: 1 -> 0
            next = collapseProgress + max(delta, -maxDeltaOpenPerTick)
        } else if delta > 0 { // closing: 0 -> 1
            next = collapseProgress + min(delta,  maxDeltaClosePerTick)
        }

        // Minimal step per tick
        let minStep = (speed < slowVelThreshold) ? minStepSlow : minStepFast
        if abs(next - collapseProgress) < minStep {
            if abs(goal - collapseProgress) <= minStep { next = goal } else { return }
        }

        // Final snaps
        if next <= snapLo { next = 0 }
        if next >= snapHi { next = 1 }

        withoutAnimation { collapseProgress = next }
    }

    // MARK: - Offset reader -> compute TARGET only

    private var measuringAnchor: some View {
        Color.clear
            .frame(height: 0.01)
            .background(
                GeometryReader { g in
                    let y = g.frame(in: .named("MenuScrollSpace")).minY
                    Color.clear.preference(key: ScrollOffsetPreferenceKey.self, value: y)
                }
            )
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { y in
                if isProgrammaticScroll { return }

                // round to 0.5pt to tame noise
                let yRounded = (y * 2).rounded() / 2
                currentY = yRounded

                // velocity (pt/s)
                let now = ProcessInfo.processInfo.systemUptime
                if lastTime > 0, lastY.isFinite {
                    let dt = max(0.001, now - lastTime)
                    currentVelocity = (yRounded - lastY) / CGFloat(dt)
                }
                lastY = yRounded
                lastTime = now

                // y deadzone
                if lastAcceptedY.isFinite, abs(yRounded - lastAcceptedY) < yDeadzone { return }
                lastAcceptedY = yRounded

                // raw progress from y
                let promoH = max(promoHeightMeasured, 1)
                var raw = min(1, max(0, -yRounded / promoH))

                // fast flick up: don't open until near very top
                if currentVelocity < -fastVelUpThreshold, yRounded < -releaseOpenNearTop {
                    raw = 1
                }

                // do not auto-open promo when jumping to 1st until at exact top
                if allowAutoOpenAtTopOnly {
                    if yRounded > -topTolerance {
                        allowAutoOpenAtTopOnly = false
                    } else {
                        raw = 1
                    }
                }

                // soft snaps
                if raw <= snapLo { raw = 0 }
                if raw >= snapHi { raw = 1 }

                targetProgress = raw
            }
    }

    // MARK: - Grid

    private func grid(for items: [MenuItem]) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items, id: \.id) { item in
                MenuItemTile(
                    item: item,
                    onAdd: { it in coordinator.presentedSheet = .menuTileDetails(tile: it) },
                    addToCart: addToCart,
                    itemCart: itemCart,
                    itemsCart: $itemsCart
                )
                .aspectRatio(1, contentMode: .fit)
                .background(
                    GeometryReader { g in
                        Color.clear.preference(key: RowHeightPreferenceKey.self, value: g.size.height)
                    }
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }

    // MARK: - Headers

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
            .anchorPreference(key: HeaderBoundsKey.self, value: .bounds) { [category.id: $0] }
    }

    private func updateActiveCategory(using positions: [Int: CGFloat]) {
        guard !positions.isEmpty else { return }

        let baseTrigger: CGFloat = promoHeightMeasured
        let rowSpacing: CGFloat = 12

        // short last section adaptation
        if let lastID = vm.categories.last?.id,
           let lastY = positions[lastID],
           Int(ceil(Double(vm.items.filter { $0.category.id == lastID }.count) / 2.0)) < 3
        {
            let itemsInLast = vm.items.filter { $0.category.id == lastID }.count
            let rowsInLast = max(1, Int(ceil(Double(itemsInLast) / 2.0)))

            var effectiveRows: CGFloat = 0
            switch rowsInLast {
            case 1: effectiveRows = 2
            case 2: effectiveRows = 1.5
            default: break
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

// MARK: - Collapsible promo (no inner animations)

private struct CollapsiblePromoStrip: View {
    let collapseProgress: CGFloat
    var onHeightMeasured: (CGFloat) -> Void = { _ in }

    private let tiles: [PromoTile] = [
        .init(id: 1, title: "Избранное", systemImage: "heart.fill"),
        .init(id: 2, title: "История", systemImage: "clock.arrow.circlepath"),
        .init(id: 3, title: "Сезонное", systemImage: "leaf.fill"),
        .init(id: 4, title: "Новинки", systemImage: "sparkles"),
        .init(id: 5, title: "Акции", systemImage: "percent")
    ]

    @State private var contentHeight: CGFloat = 0

    var body: some View {
        let visible = max(0, min(1, 1 - collapseProgress))
        let height = contentHeight * visible

        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(tiles) { tile in
                        HStack(spacing: 8) {
                            Image(systemName: tile.systemImage).font(.headline).opacity(0.7)
                            Text(tile.title).font(.callout.weight(.semibold))
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(Color.secondary.opacity(0.08))
                        .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    GeometryReader { g in
                        Color.clear
                            .onAppear {
                                if contentHeight != g.size.height {
                                    contentHeight = g.size.height
                                    onHeightMeasured(g.size.height)
                                }
                            }
                            .onChange(of: g.size.height) { _, new in
                                if contentHeight != new {
                                    contentHeight = new
                                    onHeightMeasured(new)
                                }
                            }
                    }
                )
            }
            .frame(height: max(0, height), alignment: .top)
            .opacity(visible)
            .scaleEffect(x: 1, y: max(0.9, 0.9 + 0.1 * visible), anchor: .top)
        }
    }
    private struct PromoTile: Identifiable {
        let id: Int
        let title: String
        let systemImage: String
    }
}

// MARK: - Helpers

@inline(__always)
private func withoutAnimation(_ body: () -> Void) {
    var transaction = Transaction()
    transaction.disablesAnimations = true
    withTransaction(transaction, body)
}
