//
//  ProfileView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 26.11.2025.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @EnvironmentObject var coordinator: Coordinator
    
    @State var name: String = ""
    @State var phone: String = ""
    @State var email: String = ""
    @State var address: String = ""
    
    @Environment(\.openURL) private var openURL
    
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
                    
                    base
                    
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
//            viewModel.loadUser()
            if viewModel.user == nil {
                viewModel.loadMockUser()
            } else {
                onUser()
            }
        }
        .onChange(of: viewModel.user) {
            onUser()
        }
    }
    
    private func onUser() {
        guard let new = viewModel.user else { return }
        name = new.name ?? ""
        phone = new.phone
        email = new.email ?? ""
        address = new.myAddress ?? ""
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
                    action: {
                        coordinator.push(.historyOfOrders)
//                        withAnimation { isOrders = true }
                    }
                )
                .accessibilityIdentifier("profile.historyButton")
                
                ProfileMenuButton(
                    icon: "message",
                    title: "Поддержка",
                    cardColor: cardColor,
                    action: {
                        guard let url = URL(string: "https://t.me/@CoffeeNyamNyam") else { return }
                        openURL(url)
                    }
                )
                .accessibilityIdentifier("profile.supportButton")
                
                ProfileMenuButton(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Выйти из профиля",
                    cardColor: cardColor,
                    action: viewModel.logout
                )
                .accessibilityIdentifier("profile.logoutButton")
                
                Button("Удалить аккаунт") {
                    viewModel.deliteAccount()
                }
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(.red)
                .padding(.top, 16)
            }
        }
    }

    private var header: some View {
        ZStack {
            Text("Профиль")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.brandGreen)

            HStack {
                BackButton(close: {
                    coordinator.pop()
                    viewModel.saveUserLockal(name: name, phone: phone, email: email, address: address)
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
