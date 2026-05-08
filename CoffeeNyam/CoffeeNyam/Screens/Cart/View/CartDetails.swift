//
//  CartDetails.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 15.10.2025.
//

import SwiftUI


struct CartDetails: View {
    @EnvironmentObject var vm: CartViewModel
    let close: () -> Void
    let toPay: () -> Void
    let toppings: (MenuItem) -> [Topping]
    let setOrder: (Order) -> Void
    
    @State var toClose: () -> Void = {}
    
    @State var changeItem: ((MenuItem) -> Void)? = nil
    @State var currentItem: MenuItem? = nil
    
    @State private var mode: DeliveryMode = .pickup
    
    var body: some View {
        if let currentItem_ = currentItem {
            MenuTileDetailsNew(item: currentItem_, close: { withAnimation {
                currentItem = nil
                changeItem = nil
            } }, addToCart: changeItem ?? { _ in }, possibleToppings: toppings(currentItem_), isSub: true)
        } else {
            cart
        }
    }
    
    private var cart: some View {
        VStack {
            VStack {
                DeliveryPickupSwitcher(mode: $mode)
                    .padding(12)
                
                Spacer()
                    .frame(height: 8)
                
                Text("Корзина")
                    .font(.title)
                    .foregroundColor(.brandGreen)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                
                ScrollView {
                    castList
                    
                    Divider()
                        .padding(.horizontal, 12)
                    
                    cutlery
                    
                    VStack {
                        switch(mode) {
                        case .pickup:
                            pickUp
                        case .delivery:
                            delivery
                        }
                        
                        CommentField(text: $vm.comment)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .padding(12)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
            }
            .onAppear {
                toClose = {
                    if vm.items.isEmpty {
                        close()
                    }
                }
            }
            
            PayButton(
                preparationTimeText: "\(vm.timeToCook) мин",
                priceText: "\(vm.summCount)₽"
            ) {
                let order = vm.makeOrder(mode: mode)
                setOrder(order)
                vm.setAddress(vm.deliveryAddress)
                vm.resetInformation()
                close()
            }
            .padding(.horizontal, 12)
            .disabled(mode == .delivery && vm.deliveryAddress == "")
        }
        .onAppear {
            vm.address = Address.nearestAddress ?? .firstAddress
            vm.deliveryAddress = vm.getAddress()
        }
    }
    
    private var pickUp: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Самовывоз")
                .font(.title)
                .foregroundColor(.brandGreen)
            
            AddressDisclosurePicker(
                mode: mode,
                selection: $vm.address,
                deliveryText: $vm.deliveryAddress,
                firstTitle: "Адрес кафе",
                secondTitle: "Адрес кафе 2"
            )
            
            PickupTimeBlock(
                cookingMinutes: vm.timeToCook,
                selectedPickupDate: $vm.timeToGetOrder
            )
        }
    }

    private var delivery: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Доставка, \(20 + vm.timeToCook)-\(30 + vm.timeToCook) мин")
                .font(.title)
                .foregroundColor(.brandGreen)
            
            AddressDisclosurePicker(
                mode: mode,
                selection: $vm.address,
                deliveryText: $vm.deliveryAddress
            )
        }
    }
    
    private var castList: some View {
        ForEach(Array(vm.items), id: \.key) { pair in
            let key = pair.key
            let count = pair.value
            
            CartItem(
                key: key,
                count: count,
                pricePerItem: vm.pricePerItem,
                itemCart: vm.updateCart,
                toClose: toClose
            )
            .onTapGesture {
                withAnimation {
                    currentItem = key
                    changeItem = { vm.items.replace(key: key, with: ($0, count)) }
                }
            }
        }
    }
    
    private var cutlery: some View {
        HStack {
            HStack {
                Image(systemName: "fork.knife")
                
                Text("Столовые приборы")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(.brandGreen)
            
            Spacer()
            
            CustomStepper(leftButton: {
                if vm.cutlery <= 0 { return }
                vm.cutlery -= 1
            },
              count: vm.cutlery,
              rightButton: {
                if vm.cutlery >= 99 { return }
                vm.cutlery += 1
            })
        }
        .padding(12)
    }
}
