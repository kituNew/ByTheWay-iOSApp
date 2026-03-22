//
//  CustomAsyncImage.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 10.03.2026.
//

import SwiftUI

struct CustomAsyncImage: View {
    var urlString: String
    var placeholder: String?
    var errorHolder: String = "cup.and.saucer.fill"
    static var loadImage: (URL) async throws -> UIImage? = { _ in nil }
    
    @State private var imageMain: UIImage? = nil
    
    var body: some View {
        Group {
            if let placeholder = placeholder {
                Image(placeholder)
                    .resizable()
                    .scaledToFit()
            } else {
                image
            }
        }
    }
    
    private var image: some View {
        Group {
            if let url = URL(string: urlString), !urlString.isEmpty {
                Group {
                    if let imageMain = imageMain {
                        Image(uiImage: imageMain)
                            .resizable()
                            .scaledToFit()
                            .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 10)
                    } else {
                        progressView
                    }
                }
                .onAppear {
                    imageMaker(url)
                }
            } else {
                errorHolderView
            }
        }
    }
    
    private var errorHolderView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.black.opacity(0.06))

            Image(systemName: errorHolder)
                .font(.system(size: 20))
                .foregroundStyle(Color.black.opacity(0.25))
        }
    }
    
    private var progressView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18).fill(Color.black.opacity(0.05))
            ProgressView()
        }
    }

    private func imageMaker(_ url: URL) {
        Task {
            let img = try? await CustomAsyncImage.loadImage(url)
            await MainActor.run {
                self.imageMain = img
            }
        }
    }
}
