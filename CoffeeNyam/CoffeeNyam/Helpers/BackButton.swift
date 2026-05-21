//
//  BackButton.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 24.03.2026.
//

import SwiftUI

struct BackButton: View {
    let close: () -> Void
    
    var body: some View {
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
        .accessibilityIdentifier("navigation.backButton")
    }
}
