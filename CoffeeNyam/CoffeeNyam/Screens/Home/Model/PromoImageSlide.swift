//
//  PromoImageSlide.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 04.02.2026.
//

struct PromoImageSlide: Identifiable, Equatable {
    let id: String
    let imageUrl: String
    let imageMock: String
    
    
    init(id: String, imageUrl: String = "", imageName: String = "PromoMock1") {
        self.id = id
        self.imageUrl = imageUrl
        self.imageMock = imageName
    }
    
    init(dto: PromoDTO) {
        self.init(id: dto.id ?? "", imageUrl: dto.image)
    }
}
