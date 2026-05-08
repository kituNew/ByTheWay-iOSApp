//
//  ImageService.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import Foundation
import CryptoKit
import SwiftUI


final class ImageService: ImageServiceProtocol {
    private let session: URLSession
    private let localStorageManager: LocalStorageProtocol
    
    init(session: URLSession = .shared, localStorageManager: LocalStorageProtocol) {
        self.session = session
        self.localStorageManager = localStorageManager
    }
    
    
    func downloadImage(from url: URL) async throws -> UIImage {
        if let cachedImage = try? fetchImageFromCache(url: url) {
            return cachedImage
        }
        
        let (tempLocalUrl, response) = try await session.download(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.invalidServerResponseCode(
                (response as? HTTPURLResponse)?.statusCode ?? 0
            )
        }
        
        let imageData = try Data(contentsOf: tempLocalUrl)
        
        guard let uiImage = UIImage(data: imageData) else {
            throw NetworkError.internalError
        }
        
        try saveImageToCache(uiImage: uiImage, url: url)
        
        return uiImage
    }
    
    func saveImageToCache(uiImage: UIImage, url: URL) throws {
        let cacheKey = generateCacheKey(for: url)
        
        guard let imageData = uiImage.pngData() else {
            throw NetworkError.internalError
        }
        
        try localStorageManager.save(
            imageData,
            forKey: cacheKey,
            storageType: .caches
        )
    }
    
    func fetchImageFromCache(url: URL) throws -> UIImage? {
        let cacheKey = generateCacheKey(for: url)
        
        guard let imageData: Data = try localStorageManager.fetch(
            forKey: cacheKey,
            storageType: .caches
        ) else {
            return nil
        }
        
        guard let uiImage = UIImage(data: imageData) else {
            try? localStorageManager.remove(forKey: cacheKey, storageType: .caches)
            return nil
        }
        
        return uiImage
    }
    
    private func generateCacheKey(for url: URL) -> String {
        let data = Data(url.absoluteString.utf8)
        let digest = SHA256.hash(data: data)
        let hex = digest.map { String(format: "%02x", $0) }.joined()
        return "image_cache_" + hex
    }
    
}
