//
//  ProfileView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 26.11.2025.
//

import SwiftUI

struct ProfileView: View {
    @StateObject var viewModel: MenuViewModel
    @EnvironmentObject var coordinator: Coordinator
    
    @State var name: String = ""
    @State var phone: String = ""
    @State var email: String = ""
    @State var address: String = ""
    
    @Environment(\.openURL) private var openURL
    
    private let backgroundColor = Color(red: 247/255, green: 245/255, blue: 239/255)
    private let cardColor = Color(red: 240/255, green: 238/255, blue: 231/255)
    
    @State var isOrders: Bool = false

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack {
                VStack(spacing: 0) {
                    header
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    
                    if isOrders {
                        ordersHistory
                    } else {
                        base
                    }
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            name = coordinator.user.name ?? ""
            phone = coordinator.user.phone
            email = coordinator.user.email ?? ""
            address = coordinator.user.myAddress ?? ""
        }
    }
    
    private var ordersHistory: some View {
        Group {
            if coordinator.user.orders.isEmpty {
                Text("У вас ещё не было заказов")
            } else {
                ScrollView {
                    ForEach(coordinator.user.orders) { order in
                        OrderTileView(
                            order: order,
                            previewItems: Array(order.cart.keys.prefix(3)),
                            isExpanded: true
                        ) { item in
                            CustomAsyncImage(urlString: item.imageURL, placeholder: item.imagePlaseholder)
                        }
                    }
                }
            }
        }
    }
    
    private var base: some View {
        VStack {
            VStack(spacing: 8) {
                ProfileInfoField(
                    title: "Имя",
                    value: $name,
                    cardColor: cardColor
                )
                
                ProfileInfoField(
                    title: "Телефон",
                    value: $phone,
                    cardColor: cardColor
                )
                
                ProfileInfoField(
                    title: "Эл. почта",
                    value: $email,
                    cardColor: cardColor
                )
                
                ProfileInfoField(
                    title: "Мой адрес",
                    value: $address,
                    cardColor: cardColor
                )
            }
            .padding(.bottom, 20)
            
            VStack(spacing: 8) {
                ProfileMenuButton(
                    icon: "clock.arrow.circlepath",
                    title: "История заказов",
                    cardColor: cardColor,
                    action: { withAnimation { isOrders = true } }
                )
                
                ProfileMenuButton(
                    icon: "message",
                    title: "Поддержка",
                    cardColor: cardColor,
                    action: {
                        guard let url = URL(string: "https://t.me/@CoffeeNyamNyam") else { return }
                        openURL(url)
                    }
                )
                
                ProfileMenuButton(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Выйти из профиля",
                    cardColor: cardColor,
                    action: coordinator.logout
                )
                
                Button("Удалить аккаунт") {
                    coordinator.deliteAccount()
                }
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(.red)
                .padding(.top, 16)
            }
        }
    }

    private var header: some View {
        ZStack {
            Text(isOrders ? "История заказов" : "Профиль")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.brandGreen)

            HStack {
                BackButton(close: isOrders ? {
                    withAnimation { isOrders.toggle() }
                } : {
                    coordinator.presentedSheet = nil
                    coordinator.saveUser(name: name, phone: phone, email: email, address: address)
                })

                Spacer()
            }
        }
        .frame(height: 52)
    }
}

private struct ProfileInfoField: View {
    let title: String
    @Binding var value: String
    let cardColor: Color

    var body: some View {
        HStack {
            TextField(title, text: $value)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color.black.opacity(0.75))

            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .frame(maxWidth: .infinity)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

private struct ProfileMenuButton: View {
    let icon: String
    let title: String
    let cardColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.brandGreen)
                    .frame(width: 22)

                Text(title)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.brandGreen)

                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 56)
            .frame(maxWidth: .infinity)
            .background(cardColor)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.brandGreen.opacity(0.18), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}


struct OrderTileView<ItemImage: View>: View {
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
                
//                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 4) {
                    Text(dateText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(titleColor)
                        .lineLimit(1)

                    Text("Номер заказа \(shortOrderNumber)")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(subtitleColor)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .frame(alignment: .trailing)

//                Spacer(minLength: 8)
//
//                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundStyle(green)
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
            .frame(width: 40, height: 40)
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
