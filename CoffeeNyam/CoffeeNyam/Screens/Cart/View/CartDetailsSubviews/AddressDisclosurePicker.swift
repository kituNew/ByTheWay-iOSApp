import SwiftUI
import CoreLocation

struct AddressDisclosurePicker: View {
    let mode: DeliveryMode
    let addresses: [Address]

    @Binding var selection: Address?
    @Binding var deliveryText: String

    @State private var isExpanded = false

    private var headerText: String {
        switch mode {
        case .delivery:
            return deliveryText.isEmpty ? "Адрес доставки" : deliveryText

        case .pickup:
            return selection?.address ?? addresses.first?.address ?? "Выберите кафе"
        }
    }

    private var headerIcon: String {
        mode == .delivery ? "mappin.and.ellipse" : "cup.and.saucer"
    }

    var body: some View {
        DisclosureSwitcher(
            icon: headerIcon,
            title: headerText,
            isExpanded: $isExpanded
        ) {
            VStack(spacing: 10) {
                if mode == .pickup {
                    ForEach(addresses) { address in
                        optionRow(
                            title: address.address,
                            isSelected: selection == address
                        ) {
                            selection = address
                            collapse()
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        optionRow(title: "Доставка", isSelected: true) {}

                        TextField("Введите адрес доставки", text: $deliveryText)
                            .textInputAutocapitalization(.sentences)
                            .autocorrectionDisabled(false)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(
                                Color.white,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
                            )
                            .accessibilityIdentifier("cartDetails.deliveryAddressTextField")
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 14)
        }
        .accessibilityIdentifier(mode == .delivery ? "cartDetails.deliveryAddressPicker" : "cartDetails.pickupAddressPicker")
        .onChange(of: mode) {
            if mode == .pickup, selection == nil {
                selection = addresses.first
            }

            withAnimation(.easeInOut(duration: 0.18)) {
                isExpanded = false
            }
        }
    }

    private func collapse() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isExpanded = false
        }
    }

    private func optionRow(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.brandGreen : Color.black.opacity(0.55))

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.brandGreen)
                }
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
