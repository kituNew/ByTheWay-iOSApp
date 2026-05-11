//
//  CollapsiblePromoImageCarousel.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 04.02.2026.
//

import SwiftUI

struct CollapsiblePromoImageCarousel: View {
    let collapseProgress: CGFloat
    var onHeightMeasured: (CGFloat) -> Void = { _ in }

    @Binding var slides: [PromoImageSlide]
    var onTap: ((PromoImageSlide) -> Void)? = nil
    
    @Binding var currentOrder: Order?
    
    var orderViewHeight: CGFloat
    let bannerHeight: CGFloat

    var isAutoScrollEnabled: Bool = false

    var autoScrollInterval: TimeInterval = 4
    var pauseAfterUserInteraction: TimeInterval = 4

    @State private var selection: Int = 0
    @State private var nextAutoScrollAllowedAt: Date = .distantPast

    @Environment(\.scenePhase) private var scenePhase

    private let cornerRadius: CGFloat = 22
    private let vSpacing: CGFloat = 8
    private let dotSize: CGFloat = 7
    private let dotsBottomPadding: CGFloat = 4

    private let whiteBG = Color.white

    private let ticker = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    private var totalHeight: CGFloat {
        guard !slides.isEmpty else { return 0 }
        let dotsPart: CGFloat = slides.count > 1 ? (vSpacing + dotSize + dotsBottomPadding) : 0
        let orderViewHeightFinal: CGFloat = currentOrder == nil ? 0 : orderViewHeight + 10
        return bannerHeight + dotsPart + orderViewHeightFinal
    }

    var body: some View {
        VStack(spacing: vSpacing) {
            if slides.isEmpty {
                EmptyView()
            } else {
                TabView(selection: $selection) {
                    ForEach(Array(slides.enumerated()), id: \.offset) { idx, slide in
                        ZStack {
                            whiteBG

                            CustomAsyncImage(urlString: slide.imageUrl, resize: true)
                                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                                .frame(maxWidth: .infinity, maxHeight: bannerHeight)
                        }
                        .frame(height: bannerHeight)
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                        .clipped()
                        .padding(.horizontal, 16)
                        .tag(idx)
                        .contentShape(Rectangle())
                        .onTapGesture { onTap?(slide) }
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: bannerHeight)
                .background(whiteBG)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            guard isAutoScrollEnabled else { return }
                            nextAutoScrollAllowedAt = Date().addingTimeInterval(pauseAfterUserInteraction)
                        }
                        .onEnded { _ in
                            guard isAutoScrollEnabled else { return }
                            nextAutoScrollAllowedAt = Date().addingTimeInterval(pauseAfterUserInteraction)
                        }
                )

                if slides.count > 1 {
                    HStack(spacing: 8) {
                        ForEach(0..<slides.count, id: \.self) { i in
                            Circle()
                                .fill(i == selection ? Color.brandGreen : Color.black.opacity(0.18))
                                .frame(width: dotSize, height: dotSize)
                        }
                    }
                    .padding(.bottom, dotsBottomPadding)
                }
            }
            
            orderViewLayer
        }
        .background(whiteBG)
        .onAppear {
            onHeightMeasured(totalHeight)
            nextAutoScrollAllowedAt = isAutoScrollEnabled
                ? Date().addingTimeInterval(autoScrollInterval)
                : .distantFuture
        }
        .onChange(of: currentOrder) {
            onHeightMeasured(totalHeight)
            selection = min(selection, max(0, slides.count - 1))
            nextAutoScrollAllowedAt = isAutoScrollEnabled
                ? Date().addingTimeInterval(autoScrollInterval)
                : .distantFuture
        }
        .onChange(of: slides.count) { _, _ in
            onHeightMeasured(totalHeight)
            selection = min(selection, max(0, slides.count - 1))
            nextAutoScrollAllowedAt = isAutoScrollEnabled
                ? Date().addingTimeInterval(autoScrollInterval)
                : .distantFuture
        }
        .onChange(of: isAutoScrollEnabled) { _, enabled in
            nextAutoScrollAllowedAt = enabled
                ? Date().addingTimeInterval(autoScrollInterval)
                : .distantFuture
        }
        .onChange(of: scenePhase) { _, phase in
            guard isAutoScrollEnabled else { return }
            if phase != .active {
                nextAutoScrollAllowedAt = .distantFuture
            } else {
                nextAutoScrollAllowedAt = Date().addingTimeInterval(autoScrollInterval)
            }
        }
        .onReceive(ticker) { _ in
            guard isAutoScrollEnabled else { return }
            guard scenePhase == .active else { return }
            guard slides.count > 1 else { return }
            guard Date() >= nextAutoScrollAllowedAt else { return }

            withAnimation(.easeInOut(duration: 0.35)) {
                selection = (selection + 1) % slides.count
            }
            nextAutoScrollAllowedAt = Date().addingTimeInterval(autoScrollInterval)
        }
    }
    
    @ViewBuilder
    private var orderViewLayer: some View {
        if let currentOrderBinding = Binding($currentOrder) {
            let order = currentOrderBinding.wrappedValue

            OrderView(
                currentOrder: currentOrderBinding,
                height: orderViewHeight,
                onHide: {
                    currentOrder = nil
                },
                orderId: order.id
            )
        }
    }
}
