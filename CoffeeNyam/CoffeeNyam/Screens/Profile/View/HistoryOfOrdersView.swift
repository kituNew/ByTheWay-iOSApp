//
//  HistoryOfOrdersView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import SwiftUI

struct HistoryOfOrdersView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @EnvironmentObject var coordinator: Coordinator
    
    private let backgroundColor = Color(red: 247/255, green: 245/255, blue: 239/255)
    private let cardColor = Color(red: 240/255, green: 238/255, blue: 231/255)
    
    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack {
                VStack(spacing: 0) {
                    header
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    
                    ordersHistory
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var header: some View {
        ZStack {
            Text("История заказов")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.brandGreen)
                .accessibilityIdentifier("historyProfile.mainText")

            HStack {
                BackButton(close: {
                    coordinator.pop()
                })

                Spacer()
            }
        }
        .frame(height: 52)
    }
    
    private var ordersHistory: some View {
        Group {
            if let ord = viewModel.user?.orders, !ord.isEmpty {
                ScrollView {
                    ForEach(ord) { order in
                        OrderTileView(
                            order: order,
                            previewItems: Array(order.cart.keys.prefix(3)),
                            isExpanded: true
                        ) { item in
                            CustomAsyncImage(urlString: item.imageURL/*, placeholder: item.imagePlaseholder*/)
                        }
                    }
                }
            } else {
                Text("У вас ещё не было заказов")
            }
        }
    }
}

private struct OrderTileView<ItemImage: View>: View {
    let order: Order
    let previewItems: [MenuItem]
    var isExpanded: Bool = true
    var action: () -> Void = {}

    @ViewBuilder let itemImage: (MenuItem) -> ItemImage

    private let green = Color(red: 62 / 255, green: 181 / 255, blue: 73 / 255)
    private let titleColor = Color(red: 66 / 255, green: 176 / 255, blue: 76 / 255)
    private let subtitleColor = Color(red: 183 / 255, green: 177 / 255, blue: 168 / 255)
    private let cardColor = Color(red: 248 / 255, green: 246 / 255, blue: 240 / 255)
    private let imageBackground = Color(red: 239 / 255, green: 237 / 255, blue: 231 / 255)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                statusView

                HStack(spacing: 8) {
                    ForEach(Array(previewItems.prefix(3).enumerated()), id: \.offset) { _, item in
                        itemPreview(item)
                    }
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 4) {
                    Text(dateText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(titleColor)
                        .lineLimit(1)

                    Text("Номер заказа \(shortOrderNumber)")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(subtitleColor)
                        .lineLimit(1)
                }
                .multilineTextAlignment(.trailing)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(cardColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.black.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
            )
        }
        .buttonStyle(.plain)
    }

    private var statusView: some View {
        ZStack {
            Circle()
                .fill(green)

            Image(systemName: "checkmark")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: 32, height: 32)
    }

    private func itemPreview(_ item: MenuItem) -> some View {
        itemImage(item)
            .frame(width: 35, height: 35)
            .background(imageBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var dateText: String {
        self.dateFormatter.string(from: order.timeToGetOrder)
    }

    private var shortOrderNumber: String {
        let digits = order.id.uuidString.filter(\.isNumber)
        if !digits.isEmpty {
            return String(digits.prefix(4))
        }
        return String(order.id.uuidString.prefix(4)).uppercased()
    }

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM 'в' HH:mm"
        return formatter
    }()
}
