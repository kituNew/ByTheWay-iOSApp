//
//  CoffeeshopPagerViewVertical.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 02.10.2025.
//

import SwiftUI
import Combine
import UIKit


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
    static var defaultValue: [String: Anchor<CGRect>] = [:]
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}


struct CoffeeshopPagerViewVertical: View {
    @ObservedObject var vm: MenuViewModel
    @EnvironmentObject var coordinator: Coordinator

    @State private var activeCategoryID: String? = nil
    @State private var rowHeight: CGFloat = 0

    @State private var collapseProgress: CGFloat = 0
    @State private var targetProgress: CGFloat = 0
    @State private var promoHeightMeasured: CGFloat = 0

    @State private var isProgrammaticScroll: Bool = false
    @State private var allowAutoOpenAtTopOnly: Bool = false

    @State private var lastAcceptedY: CGFloat = .infinity
    @State private var lastY: CGFloat = .infinity
    @State private var lastTime: TimeInterval = 0
    @State private var currentVelocity: CGFloat = 0
    @State private var currentY: CGFloat = 0

    private let ticker = Timer.publish(every: 1.0/120.0, on: .main, in: .common).autoconnect()

    private let tabBarHeight: CGFloat = 48
    private let yDeadzone: CGFloat = 0.7
    private let topTolerance: CGFloat = 1.0
    private let snapLo: CGFloat = 0.02
    private let snapHi: CGFloat = 0.985
    private let scrollAnim: Double = 0.22

    private let emaFast: CGFloat = 0.35
    private let emaSlow: CGFloat = 0.12
    private let slowVelThreshold: CGFloat = 20
    private let minStepFast: CGFloat = 0.003
    private let minStepSlow: CGFloat = 0.02

    private let stickZoneTop: CGFloat = 0.006
    private let escapeDeltaTop: CGFloat = 0.015
    private let stickZoneBottom: CGFloat = 0.008
    private let escapeDeltaBottom: CGFloat = 0.018

    private let fastVelUpThreshold: CGFloat = 800
    private let releaseOpenNearTop: CGFloat = 24

    private let maxDeltaOpenPerTick: CGFloat = 0.05
    private let maxDeltaClosePerTick: CGFloat = 0.055

    private let snapHiClose: CGFloat = 0.985

    private let screenScale: CGFloat = UIScreen.main.scale
    
    
    private let orderViewHeight: CGFloat = 170
    private let bannerHeight: CGFloat = { MenuViewModel.isPad ? 300 : 190 }()
    
    var currentMeasured: CGFloat { vm.currentOrder == nil ? bannerHeight + 19 : bannerHeight + 29 + orderViewHeight }

    private var visiblePromoHeight: CGFloat {
        let raw = promoHeightMeasured * max(0, min(1, 1 - collapseProgress))
        let q = (raw * screenScale).rounded() / screenScale
        return max(0, q)
    }

    let addToCart: (MenuItem) -> Void
    let itemCart: (MenuItem, Int) -> Void
    let countItems: (MenuItem) -> Int

    var body: some View {
        Group {
            if vm.isLoadingItems {
                CoffeeshopLoadingPagerViewVertical(
                    isError: false,
                    retry: {},
                    bannerHeight: bannerHeight,
                    tilesHeight: tabBarHeight
                )
            } else if let _ = vm.errorItems {
                CoffeeshopLoadingPagerViewVertical(
                    isError: true,
                    retry: vm.loadMenu,
                    bannerHeight: bannerHeight,
                    tilesHeight: tabBarHeight
                )
            } else {
                content
            }
        }
    }

    private var content: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .top) {

                ScrollView {
                    measuringAnchor

                    VStack(spacing: 0) {
                        Spacer(minLength: promoHeightMeasured)
                        ForEach(vm.categories, id: \.id) { category in
                            sectionHeader(category: category)
                            grid(for: vm.gruppedItems[category.id] ?? [])
                        }
                        Spacer(minLength: 32)
                    }
                }
                .padding(.top, tabBarHeight)
                .transaction { $0.animation = nil }
                .coordinateSpace(name: "MenuScrollSpace")
                .overlayPreferenceValue(HeaderBoundsKey.self) { anchors in
                    GeometryReader { proxyGeom in
                        let positions: [String: CGFloat] = anchors.mapValues { proxyGeom[$0].minY }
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
                
                let promoIsCollapsed = collapseProgress >= 0.999

                CollapsiblePromoImageCarousel(
                    collapseProgress: collapseProgress,
                    onHeightMeasured: { h in if h > 0 { promoHeightMeasured = h } },
                    slides: $vm.slides,
                    onTap: { slide in },
                    currentOrder: $vm.currentOrder,
                    orderViewHeight: orderViewHeight,
                    bannerHeight: bannerHeight
                )
                .frame(height: promoHeightMeasured == 0 ? currentMeasured : visiblePromoHeight, alignment: .top)
                .clipped()
                .background(Color.white)
                .allowsHitTesting(!promoIsCollapsed)
                .accessibilityHidden(promoIsCollapsed)
                .zIndex(0)


                CategoryTabBarVertical(
                    categories: $vm.categories,
                    activeID: activeCategoryID
                ) { id in
                    isProgrammaticScroll = true

                    let wasPromoOpen = visiblePromoHeight > 0.5
                    allowAutoOpenAtTopOnly = (id == vm.categories.first?.id)

                    withAnimation(.easeInOut(duration: scrollAnim)) {
                        proxy.scrollTo(headerID(for: id), anchor: .top)
                    }

                    resetVelocityAnchors()

                    DispatchQueue.main.asyncAfter(deadline: .now() + scrollAnim + 0.02) {
                        if wasPromoOpen {
                            targetProgress = 1
                            currentVelocity = 1000
                        }
                        isProgrammaticScroll = false
                    }

                }
                .frame(height: tabBarHeight)
                .background(.ultraThinMaterial)
                .offset(y: visiblePromoHeight)
                .transaction { $0.animation = nil }
                .zIndex(1)
            }
            .onReceive(ticker) { _ in tickEMA() }
            .onAppear {
                if activeCategoryID == nil {
                    activeCategoryID = vm.categories.first?.id
                }

                withoutAnimation {
                    targetProgress = 0
                    collapseProgress = 0
                }

                resetVelocityAnchors()
                allowAutoOpenAtTopOnly = false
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


    private func tickEMA() {
        let v = currentVelocity
        let speed = abs(v)
        let alphaBase = (speed < slowVelThreshold) ? emaSlow : emaFast
        var goal = targetProgress

        if collapseProgress <= stickZoneTop && goal < (stickZoneTop + escapeDeltaTop) {
            goal = 0
        } else if collapseProgress >= (1 - stickZoneBottom) && goal > (1 - stickZoneBottom - escapeDeltaBottom) {
            goal = 1
        }

        var next = collapseProgress + alphaBase * (goal - collapseProgress)

        let delta = next - collapseProgress
        if delta < 0 {
            next = collapseProgress + max(delta, -maxDeltaOpenPerTick)
        } else if delta > 0 {
            next = collapseProgress + min(delta,  maxDeltaClosePerTick)
        }

        let minStep = (speed < slowVelThreshold) ? minStepSlow : minStepFast
        if abs(next - collapseProgress) < minStep {
            if abs(goal - collapseProgress) <= minStep {
                next = goal
            } else {
                next = collapseProgress + (goal > collapseProgress ? minStep : -minStep)
            }
        }

        let closing = goal > collapseProgress
        if closing {
            if next >= snapHiClose && goal > 0.98 { next = 1 }
        } else {
            if next <= snapLo && goal < 0.02 { next = 0 }
        }

        next = min(max(next, 0), 1)

        withoutAnimation { collapseProgress = next }
    }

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

                let yRounded = (y * 2).rounded() / 2
                currentY = yRounded

                let now = ProcessInfo.processInfo.systemUptime
                if lastTime > 0, lastY.isFinite {
                    let dt = max(0.001, now - lastTime)
                    currentVelocity = (yRounded - lastY) / CGFloat(dt)
                }
                lastY = yRounded
                lastTime = now

                if lastAcceptedY.isFinite, abs(yRounded - lastAcceptedY) < yDeadzone { return }
                lastAcceptedY = yRounded

                let promoH = max(promoHeightMeasured, 1)
                var raw = min(1, max(0, -yRounded / promoH))

                if currentVelocity < -fastVelUpThreshold, yRounded < -releaseOpenNearTop {
                    raw = 1
                }

                if allowAutoOpenAtTopOnly {
                    if yRounded > -topTolerance {
                        allowAutoOpenAtTopOnly = false
                    } else {
                        raw = 1
                    }
                }

                if raw <= snapLo { raw = 0 }
                if raw >= snapHi { raw = 1 }

                targetProgress = raw
            }
    }


    private func grid(for items: [MenuItem]) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items, id: \.id) { item in
                MenuItemTile(
                    item: item,
                    onAdd: { it in coordinator.presentedSheet = .menuTileDetails(tile: it) },
                    addToCart: addToCart,
                    itemCart: itemCart,
                    countItems: countItems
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


    private func headerID(for categoryID: String) -> String { "HEADER_\(categoryID)" }

    @ViewBuilder
    private func sectionHeader(category: MenuCategory) -> some View {
        Spacer()
            .frame(height: 8)
            .id(headerID(for: category.id))
            .anchorPreference(key: HeaderBoundsKey.self, value: .bounds) { [category.id: $0] }
    }

    private func updateActiveCategory(using positions: [String: CGFloat]) {
        guard !positions.isEmpty else { return }

        let baseTrigger: CGFloat = 60
        let rowSpacing: CGFloat = 12

        if let lastID = vm.categories.last?.id,
           let lastY = positions[lastID],
           Int(ceil(Double(vm.items.filter { $0.category.id == lastID }.count) / 2.0)) < 3
        {
            let itemsInLast = vm.items.filter { $0.category.id == lastID }.count
            let rowsInLast = max(1, Int(ceil(Double(itemsInLast) / 2.0)))

            var effectiveRows: CGFloat = 0
            switch rowsInLast {
            case 1: effectiveRows = 1.75
            case 2: effectiveRows = 0.75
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


@inline(__always)
private func withoutAnimation(_ body: () -> Void) {
    var transaction = Transaction()
    transaction.disablesAnimations = true
    withTransaction(transaction, body)
}
