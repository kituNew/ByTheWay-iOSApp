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
            // Контейнер, чтобы прижать слайдер к низу по центру
            VStack {
                Spacer()
                SlideToOpenCart(count: vm.summCount) {
                    coordinator.presentedSheet = .cartGetPay
                }
                .environmentObject(coordinator)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: vm.summCount)
            }
            .ignoresSafeArea(.keyboard) // чтобы не прыгал при появлении клавиатуры
        }
    }
}

/// Пилюля-слайдер: тяни вправо — открывай корзину
struct SlideToOpenCart: View {
    @EnvironmentObject var coordinator: Coordinator
    let count: Int
    var onTriggered: () -> Void

    @GestureState private var dragX: CGFloat = 0
    @State private var offset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let height: CGFloat = 56
            let padding: CGFloat = 6
            let knobSize: CGFloat = height - padding * 2
            let maxOffset: CGFloat = max(0, geo.size.width - knobSize - padding * 2)
            let currentOffset = min(max(offset + dragX, 0), maxOffset)

            ZStack(alignment: .leading) {
                // Фон
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(Capsule().stroke(Color.black.opacity(0.08), lineWidth: 1))

                // Прогресс заливки по ходу перетаскивания
                Capsule()
                    .fill(Color.accentColor.opacity(0.15))
                    .frame(width: currentOffset + knobSize)

                // Текст + бейдж количества
                HStack(spacing: 10) {
                    Image(systemName: "cart.fill")
                    Text("Сдвинь, чтобы открыть")
                        .fontWeight(.semibold)
                    Spacer()
                    Text("\(count)")
                        .font(.footnote.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(Color.black.opacity(0.1), lineWidth: 1))
                }
                .padding(.horizontal, 16)

                // Ползунок
                Circle()
                    .fill(Color.accentColor)
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
                    .overlay(
                        Image(systemName: "chevron.right")
                            .font(.headline)
                            .foregroundColor(.white)
                    )
                    .frame(width: knobSize, height: knobSize)
                    .offset(x: currentOffset)
                    .padding(.all, padding)
            }
            .frame(height: height)
            .contentShape(Rectangle()) // удобнее хватать жест
            .onTapGesture {
                coordinator.presentedSheet = .cartDetails
            }
            .highPriorityGesture(
                DragGesture(minimumDistance: 4)
                    .updating($dragX) { value, state, _ in
                        state = value.translation.width
                    }
                    .onEnded { value in
                        let predicted = offset + value.translation.width
                        if predicted > maxOffset * 0.6 {
                            // Успешное «свайп до конца» → триггерим открытие и откатываем назад
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                offset = maxOffset
                            }
                            onTriggered()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                withAnimation(.spring()) { offset = 0 }
                            }
                        } else {
                            // Не дотянули — вернёмся в начало
                            withAnimation(.spring()) { offset = 0 }
                        }
                    }
            )
        }
        .frame(height: 56) // фиксированная высота для GeometryReader
    }
}
