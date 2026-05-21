//
//  PayButton.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct PayButton: View {
    let preparationTimeText: String
    let priceText: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.brandGreen)

                HStack {
                    Text(preparationTimeText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)

                    Spacer()

                    Text("Оплатить")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)

                    Spacer()

                    Text(priceText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 26)
            }
            .frame(height: 76)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("cart.payButton")
    }
}
