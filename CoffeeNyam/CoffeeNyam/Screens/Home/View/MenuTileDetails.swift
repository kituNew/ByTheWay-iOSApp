//
//  MenuTileDetails.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 13.10.2025.
//

import SwiftUI

public struct MenuTileDetails: View {
    let item: MenuItem
    let close: () -> Void
    let addToCart: (MenuItem) -> Void
    
    public var body: some View {
        VStack {
            Text(item.name)
            
            Button("Close") {
                close()
            }
            
            Button("Add") {
                addToCart(item)
                close()
            }
        }
    }
}
