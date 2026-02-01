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
    
    var body: some View {
        Text("ProfileView")
    }
}
