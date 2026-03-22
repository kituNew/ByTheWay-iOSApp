//
//  AddressDisclosurePicker.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct AddressDisclosurePicker: View {
    let mode: DeliveryMode

    @Binding var selection: Address
    @Binding var deliveryText: String

    @State private var isExpanded = false

    let firstTitle: String
    let secondTitle: String

    init(
        mode: DeliveryMode,
        selection: Binding<Address>,
        deliveryText: Binding<String>,
        firstTitle: String = "Адрес кафе",
        secondTitle: String = "Адрес кафе 2"
    ) {
        self.mode = mode
        self._selection = selection
        self._deliveryText = deliveryText
        self.firstTitle = firstTitle
        self.secondTitle = secondTitle
    }

    private var headerText: String {
        switch mode {
        case .delivery:
            return deliveryText.isEmpty ? "Адрес доставки" : deliveryText

        case .pickup:
            switch selection {
            case .firstAddress:
                return firstTitle
            case .secondAssress:
                return secondTitle
//            case .delivery:
//                return firstTitle
            }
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
                    optionRow(title: firstTitle, isSelected: selection == .firstAddress) {
                        selection = .firstAddress
                        collapse()
                    }

                    optionRow(title: secondTitle, isSelected: selection == .secondAssress) {
                        selection = .secondAssress
                        collapse()
                    }
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        optionRow(title: "Доставка", isSelected: true) {}

                        TextField("Введите адрес доставки", text: $deliveryText)
                            .textInputAutocapitalization(.sentences)
                            .autocorrectionDisabled(false)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
                            )
//                            .onChange(of: deliveryText) {
//                                selection = .delivery
//                            }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 14)
        }
//        .onAppear {
//            normalizeSelectionForMode()
//        }
        .onChange(of: mode) {
//            normalizeSelectionForMode()
            withAnimation(.easeInOut(duration: 0.18)) {
                isExpanded = false
            }
        }
    }

    private func normalizeSelectionForMode() {
        if mode == .pickup {
            selection = Address.nearestAddress ?? .firstAddress
        }
//        switch mode {
//        case .delivery:
//            selection = .delivery
//
//        case .pickup:
//            if case .delivery = selection {
//                selection = .firstAddress
//            }
//        }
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
