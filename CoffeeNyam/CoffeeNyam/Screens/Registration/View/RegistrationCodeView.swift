//
//  RegistrationCodeView.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 01.02.2026.
//

import SwiftUI

public struct RegistrationCodeView: View {
    @EnvironmentObject private var coordinator: Coordinator
    @EnvironmentObject private var vm: RegistrationViewModel
    
    let appSessionStore: AppSessionStoreProtocol

    let phoneNumber: String
    @Binding var isAuthenticated: Bool
    
    
    @State private var isLoading: Bool = false
    @State private var code: String = ""
    @FocusState private var isKeyboardFocused: Bool

    @State private var secondsRemaining: Int = 28
    private let cooldownTotal: Int = 28

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let brandGreen = Color(red: 0.23, green: 0.69, blue: 0.26)
    private let creamBG   = Color(red: 0.98, green: 0.97, blue: 0.93)
    private let subtitleGray = Color.black.opacity(0.55)
    private let fieldBG = Color(red: 0.97, green: 0.96, blue: 0.92)

    public var body: some View {
        ZStack {
            creamBG.ignoresSafeArea()

            VStack(spacing: 0) {

                HStack {
                    Spacer()
                    Button {
                        coordinator.dismissSheet()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(brandGreen)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("registrationCode.closeButton")
                }
                .padding(.top, 10)
                .padding(.horizontal, 12)

                VStack(spacing: 10) {
                    Text("Введите код")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(brandGreen)
                        .padding(.top, 6)

                    Text("Отправили на номер\n\(phoneNumber)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(subtitleGray)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)

                codeBoxes
                    .padding(.top, 32)

                VStack(spacing: 2) {
                    Text("Никому не сообщай этот код.")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black.opacity(0.55))

                    Text(resendInfoText)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black.opacity(0.55))
                }
                .multilineTextAlignment(.center)
                .padding(.top, 18)
                .padding(.horizontal, 20)

                Spacer()

                Button {
                    guard secondsRemaining <= 0 else { return }
//                    MARK: Выключить при бекэнде
//                      + нужно договориться, чтобы эта функция также просто работал для повторной отправки кода
//                    vm.sendUser(phone: phoneNumber) { _ in
//                        secondsRemaining = cooldownTotal
//                    }
                    secondsRemaining = cooldownTotal
                } label: {
                    Text("Получить новый код")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(brandGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(secondsRemaining > 0)
                .opacity(secondsRemaining > 0 ? 0.6 : 1.0)
                .accessibilityIdentifier("registrationCode.resendButton")
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }

            hiddenCodeField
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isKeyboardFocused = true
            }
        }
        .onReceive(timer) { _ in
            guard secondsRemaining > 0 else { return }
            secondsRemaining -= 1
        }
        .onChange(of: code) { _, newValue in
            let formatted = vm.formatCode(newValue)
            if formatted != newValue {
                code = formatted
            }
            if code.count == 4 {
                guard !isLoading else { return }
                isLoading = true
                // MARK: Поменять на просто checkCode, когда подключать бэк
                vm.mockCheckCode(phoneNumber: phoneNumber, code: code, ifInvalideCode: {
                    code = ""
                    isLoading = false
                    vm.sendUser(phone: phoneNumber, completion: { _ in })
                }) {
                    isAuthenticated = true
                    appSessionStore.isAuthenticated = true
                    vm.setMockPhone(phoneNumber)
                    coordinator.dismissSheet()
                }
            }
        }
    }

    private var resendInfoText: String {
        if secondsRemaining > 0 {
            return "Новый код можно получить через \(secondsRemaining)сек"
        } else {
            return "Можно запросить новый код"
        }
    }

    private var codeBoxes: some View {
        HStack(spacing: 12) {
            ForEach(0..<4, id: \.self) { index in
                Button {
                    isKeyboardFocused = true
                } label: {
                    CodeBox(
                        text: digit(at: index),
                        placeholder: "—",
                        background: fieldBG
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    private func digit(at index: Int) -> String {
        guard index < code.count else { return "" }
        let chars = Array(code)
        return String(chars[index])
    }

    private var hiddenCodeField: some View {
        TextField("", text: Binding(
            get: { code },
            set: { newValue in
                let digits = newValue.filter(\.isNumber)
                code = String(digits.prefix(4))
            }
        ))
        .keyboardType(.numberPad)
        .textContentType(.oneTimeCode)
        .focused($isKeyboardFocused)
        .frame(width: 1, height: 1)
        .opacity(0.01)
        .allowsHitTesting(false)
        .disabled(isLoading)
        .accessibilityIdentifier("registrationCode.codeTextField")
    }
}


private struct CodeBox: View {
    let text: String
    let placeholder: String
    let background: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(background)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.black.opacity(0.10), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 2)

            Text(text.isEmpty ? placeholder : text)
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.black.opacity(text.isEmpty ? 0.25 : 0.75))
                .padding(.bottom, 2)
        }
        .frame(width: 64, height: 64)
    }
}
