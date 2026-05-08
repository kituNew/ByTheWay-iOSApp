//
//  OrderProgressView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct OrderProgressView: View {
    let status: Order.Status

    private let circleSize: CGFloat = 54
    private let lineHeight: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            let allStatuses = Order.Status.progressCases
            let segments = max(allStatuses.count - 1, 1)
            let fullLineWidth = max(0, geo.size.width - circleSize)
            let progressWidth = fullLineWidth * CGFloat(status.progressIndex) / CGFloat(segments)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.brandGreen.opacity(0.18))
                    .frame(width: fullLineWidth, height: lineHeight)
                    .offset(x: circleSize / 2)

                Capsule()
                    .fill(Color.brandGreen)
                    .frame(width: progressWidth, height: lineHeight)
                    .offset(x: circleSize / 2)

                HStack(spacing: 0) {
                    ForEach(allStatuses, id: \.self) { item in
                        stepCircle(for: item)

                        if item != allStatuses.last {
                            Spacer(minLength: 0)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func stepCircle(for item: Order.Status) -> some View {
        let isReached = item.progressIndex <= status.progressIndex

        Circle()
            .fill(isReached ? Color.brandGreen : Color.white.opacity(0.96))
            .overlay(
                Circle()
                    .stroke(
                        isReached ? Color.brandGreen : Color.brandGreen.opacity(0.12),
                        lineWidth: 1
                    )
            )
            .frame(width: circleSize, height: circleSize)
            .overlay {
                Image(systemName: item.iconName)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(
                        isReached ? Color.white : Color.brandGreen.opacity(0.38)
                    )
            }
    }
}
