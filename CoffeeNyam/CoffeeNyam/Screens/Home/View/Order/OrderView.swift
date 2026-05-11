//
//  OrderView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct OrderView: View {
    @StateObject private var vm: OrderViewModel
    @Binding var currentOrder: Order
    let height: CGFloat
    let onHide: () -> Void
    
    init(
        currentOrder: Binding<Order>,
        height: CGFloat,
        onHide: @escaping () -> Void,
        orderId: UUID
    ) {
        self._vm = StateObject(
            wrappedValue: OrderViewModel(orderId: orderId.uuidString)
        )

        self._currentOrder = currentOrder
        self.height = height
        self.onHide = onHide
    }
    
    @State private var isHiding = false
    @State private var hideWorkItem: DispatchWorkItem?

    private let cornerRadius: CGFloat = 22

    var body: some View {
        Button {
            advanceStatusStub()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(titleText)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.brandGreen)

                        Text(subtitleText)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.brandGreen)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer()

                    Image(systemName: "ellipsis")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.brandGreen)
                        .padding(.top, 4)
                }
                .padding(.top, 4)

                Spacer(minLength: 0)

                HStack(alignment: .bottom, spacing: 16) {
                    OrderProgressView(status: vm.displayedStatus)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)

                    Text(orderNumberText)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.brandGreen)
                        .padding(.bottom, 6)
                }
                .padding(.bottom, 4)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.brandGreen.opacity(0.28))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.brandGreen.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal)
        .opacity(isHiding ? 0 : 1)
        .scaleEffect(isHiding ? 0.96 : 1, anchor: .top)
        .offset(y: isHiding ? -12 : 0)
        .animation(.easeInOut(duration: 0.28), value: isHiding)
        .onAppear {
            vm.displayedStatus = currentOrder.status
            handleAutoHideIfNeeded(for: currentOrder.status)
            
            //vm.startListening()
        }
        .onChange(of: currentOrder.status) { _, newStatus in
            withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                vm.displayedStatus = newStatus
            }
            handleAutoHideIfNeeded(for: newStatus)
        }
        .onDisappear {
            hideWorkItem?.cancel()
        }
    }

    private var titleText: String {
        switch currentOrder.status {
        case .accepted, .preparing:
            return "Приготовим в \(formattedTime(currentOrder.timeToGetOrder))"
        case .readyForPickup:
            return "Можно забирать"
        case .completed:
            return "Заказ завершён"
        }
    }

    private var subtitleText: String {
        if let deliveryAdress = currentOrder.deliveryAdress {
            return "Адрес доставки: \(deliveryAdress)"
        } else {
            return "Адрес самовывоза: \(currentOrder.address.address)"
        }
    }

    private var orderNumberText: String {
        "№\(String(currentOrder.id.uuidString.prefix(4)))"
    }

    private func advanceStatusStub() {
        guard let next = currentOrder.status.next else { return }

        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            currentOrder.status = next
        }
    }

    private func handleAutoHideIfNeeded(for status: Order.Status) {
        hideWorkItem?.cancel()

        guard status == .completed else {
            if isHiding {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isHiding = false
                }
            }
            return
        }

        let workItem = DispatchWorkItem {
            withAnimation(.easeInOut(duration: 0.28)) {
                isHiding = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                onHide()
            }
        }

        hideWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: workItem)
    }

    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
