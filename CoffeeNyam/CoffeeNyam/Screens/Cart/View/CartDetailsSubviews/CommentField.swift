//
//  CommentField.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import SwiftUI

struct CommentField: View {
    @Binding var text: String

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 242/255, green: 240/255, blue: 236/255))

            if text.isEmpty {
                Text("Оставить комментарий")
                    .foregroundColor(Color.gray.opacity(0.85))
                    .padding(.horizontal, 18)
            }

            TextField("", text: $text)
                .padding(.horizontal, 18)
                .foregroundColor(.black)
        }
        .frame(height: 56)
    }
}
