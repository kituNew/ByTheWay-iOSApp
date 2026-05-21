//
//  CartView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var vm: CartViewModel
    @EnvironmentObject var coordinator: Coordinator

    var body: some View {
        if vm.items.isEmpty {
            EmptyView()
        } else {
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    CartIcon(count: vm.summCount) {
                        coordinator.presentedSheet = .cartDetails
                    }
                    .environmentObject(coordinator)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: vm.summCount)
                }
            }
            .ignoresSafeArea(.keyboard)
        }
    }
}

struct CartIcon: View {
    let count: Int
    let action: () -> Void

    private var title: String {
        "\(count.formatted(.number.grouping(.automatic))) ₽"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "cart.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)

                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
            .padding(.horizontal, 22)
            .frame(height: 38)
            .background(
                Capsule()
                    .fill(Color.brandGreen)
            )
            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .contentShape(Capsule())
        .disabled(count <= 0)
        .opacity(count <= 0 ? 0.55 : 1)
        .animation(.easeInOut(duration: 0.15), value: count)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityIdentifier("cart.floatingButton")
    }
}
