//
//  DeliveryPickupSwitcher.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct DeliveryPickupSwitcher: View {
    @Binding var mode: DeliveryMode

    private let height: CGFloat = 56
    private let corner: CGFloat = 14
    private let inset: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let segmentW = (w - inset * 2) / 2

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(Color.black.opacity(0.06))

                RoundedRectangle(cornerRadius: corner - 2, style: .continuous)
                    .fill(Color.brandGreen)
                    .frame(width: segmentW, height: height - 2 * inset)
                    .offset(x: inset + (mode == .delivery ? segmentW : 0), y: 0)

                HStack(spacing: 0) {
                    segmentButton(title: "Самовывоз", isSelected: mode == .pickup) {
                        withAnimation(.easeInOut(duration: 0.18)) { mode = .pickup }
                    }
                    .accessibilityIdentifier("cartDetails.pickupSegment")
                    
                    segmentButton(title: "Доставка", isSelected: mode == .delivery) {
                        withAnimation(.easeInOut(duration: 0.18)) { mode = .delivery }
                    }
                    .accessibilityIdentifier("cartDetails.deliverySegment")
                }
                .padding(.horizontal, inset)
            }
        }
        .frame(height: height)
        .accessibilityIdentifier("cartDetails.deliveryPickupSwitcher")
    }

    private func segmentButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(isSelected ? Color.white : Color.black.opacity(0.25))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
