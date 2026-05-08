//
//  CoffeeshopLoadingPagerViewVertical.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 23.04.2026.
//

import SwiftUI

struct CoffeeshopLoadingPagerViewVertical: View {
    @State private var startPoint = UnitPoint(x: -1, y: 0.5)
    @State private var endPoint = UnitPoint(x: 2, y: 0.5)
    
    private let gradient = Gradient(colors: [
        Color.gray.opacity(0.2),
        Color.gray.opacity(0.4),
        Color.gray.opacity(0.2)
    ])
    
    let isError: Bool
    let retry: () -> Void
    
    let bannerHeight: CGFloat
    let tilesHeight: CGFloat
    let tileWidth: CGFloat = 100
    
    private let cardRadius: CGFloat = 20
    private let imageRadius: CGFloat = 18
    private let sizeOfImage : CGFloat = UIScreen.main.bounds.size.width * 0.38
    
    var body: some View {
        VStack {
            banner
                .padding(.bottom, 19)
            
            tiles
                .padding(.bottom, 16)
            
            ScrollView {
                grid
            }
            .scrollDisabled(true)
            
            Spacer()
        }
        .onAppear {
            withAnimation(Animation.linear(duration: 0.7).repeatForever()) {
                startPoint = UnitPoint(x: 1, y: 0.5)
                endPoint = UnitPoint(x: 2, y: 0.5)
            }
        }
    }

    var banner: some View {
        Group {
            if isError {
                ZStack {
                    Color.black.opacity(0.15)
                        .frame(maxWidth: .infinity)
                        .frame(height: bannerHeight)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .padding(.horizontal, 19)
                    
                    VStack {
                        Text("Отсутствет подключение к интернету")
                            .font(.title3)
                            .bold()
                            .foregroundColor(Color.brandGreen)
                        
                        Button(action: retry) {
                            HStack {
                                Image(systemName: "progress.indicator")
                                
                                Text("Перезагрузить")
                            }
                            .foregroundColor(Color.blue)
                            .padding(4)
                            .background(Color.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                    }
                }
            } else {
                shimer
                    .frame(maxWidth: .infinity)
                    .frame(height: bannerHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal, 19)
                    .shadow(color: Color.black.opacity(0.3), radius: 22, x: 0, y: 2)
            }
        }
    }
    
    var tiles: some View {
        HStack(spacing: 16) {
            ZStack {
                Color.brandGreen
                
                shimer
            }
            .frame(width: tileWidth + 20)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            
            shimer
                .frame(width: tileWidth)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            
            shimer
                .frame(width: tileWidth)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: tilesHeight - 16)
        .padding(.horizontal, 19)
    }
    
    private var grid: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<4) { _ in
                tile
                .aspectRatio(1, contentMode: .fit)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }
    
    private var tile: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.system(size: 12, weight: .semibold))
                shimer
                    .frame(width: 40, height: 16)
            }
            .foregroundStyle(.secondary.opacity(0.55))
            
            ZStack(alignment: .bottomTrailing) {
                shimer
                    .padding(.vertical, 10)
                    .clipShape(RoundedRectangle(cornerRadius: imageRadius))
                    .contentShape(RoundedRectangle(cornerRadius: imageRadius))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(width: sizeOfImage, height: sizeOfImage*0.75)
                    .aspectRatio(1, contentMode: .fit)
            }
            
            shimer
                .frame(width: 50, height: 16)
            
            shimer
                .frame(width: sizeOfImage, height: 16, alignment: .leading)
            
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.brandGreen)
                )
                .padding(.vertical, 8)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: cardRadius)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        )
        .frame(maxWidth: .infinity)
    }

    var shimer: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(
                LinearGradient(
                    gradient: gradient,
                    startPoint: startPoint,
                    endPoint: endPoint
                )
            )
            .frame(maxWidth: .infinity)
    }
}
