import SwiftUI

struct RegistrationView: View {
    @EnvironmentObject var coordinator: Coordinator
    @EnvironmentObject var vm: RegistrationViewModel
    @Binding var isAuthenticated: Bool
    
    @State private var phone: String = ""
    
    @Environment(\.openURL) private var openURL
    
    private let brandGreen = Color(red: 0.23, green: 0.69, blue: 0.26)
    private let subtitleGray = Color.black.opacity(0.55)
    
    var body: some View {
        let isValid = vm.isNumberValid(phone)
                    
        VStack(spacing: 10) {
            Text("Укажите телефон")
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(brandGreen)
                .padding(.top, 34)
            
            Text("Сможешь быстро оформлять заказы\nи выбирать пункт самовывоза")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(subtitleGray)
                .multilineTextAlignment(.center)
            
            phoneField
                .padding(.top, 36)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 22)
        .frame(maxWidth: .infinity)
        
        Spacer()
        
        VStack(spacing: 12) {
            Button {
                let phoneNumber = "+" + phone.filter { ("0"..."9").contains($0) }
//                MARK: Разкоментировать когда подключится бэк
//                vm.sendUser(phone: phoneNumber) { isSend in
//                    if isSend {
//                        coordinator.presentedSheet = .registrationCode(phoneNumber: phoneNumber)
//                    }
//                }
                coordinator.presentedSheet = .registrationCode(phoneNumber: phoneNumber)
            } label: {
                Text("Отправить код в Telegram или СМС")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(brandGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(!isValid)
            .opacity(isValid ? 1.0 : 0.6)
            .accessibilityIdentifier("registration.sendCodeButton")
            
            VStack(spacing: 2) {
                Text("Отправляя код, вы соглашаетесь")
                    .font(.footnote)
                    .foregroundColor(.black.opacity(0.45))
                
                HStack(spacing: 4) {
                    Text("с")
                        .font(.footnote)
                        .foregroundColor(.black.opacity(0.45))
                    
                    Button {
                        if let url = URL(string: "https://coffeenyam.ru/") {
                            openURL(url)
                        }
                    } label: {
                        Text("политикой конфиденциальности")
                            .font(.footnote)
                            .foregroundColor(brandGreen)
                    }
                    .buttonStyle(.plain)
                }
            }
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        .onChange(of: phone) { _, newValue in
            let formatted = vm.formatPhoneNumber(newValue)
            if formatted != newValue {
                phone = formatted
            }
        }
        .onAppear {
            // MARK: UITest
            phone = AppLaunchConfiguration.prefilledPhoneNumber ?? ""
        }
    }
    
    private var phoneField: some View {
        TextField("Номер телефона", text: $phone)
            .font(.system(size: 18, weight: .medium))
            .keyboardType(.phonePad)
            .textContentType(.telephoneNumber)
            .foregroundColor(.black.opacity(0.75))
            .padding(.horizontal, 16)
            .padding(.vertical, 32)
            .frame(height: 56)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.black.opacity(0.10), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 2)
            .accessibilityIdentifier("registration.phoneTextField")
    }
}
