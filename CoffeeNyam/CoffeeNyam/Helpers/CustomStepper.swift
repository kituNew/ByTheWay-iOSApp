//
//  CustomStepper.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.03.2026.
//

import SwiftUI

struct CustomStepper: View {
    let leftButton: () -> Void
    let count: Int
    let rightButton: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                leftButton()
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Text("\(count)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .frame(minWidth: 16)
                .monospacedDigit()

            Button {
                rightButton()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.brandGreen, in: Capsule())
    }
}

