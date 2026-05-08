//
//  ImageServiceProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import Foundation
import SwiftUI

protocol ImageServiceProtocol {
    func downloadImage(from url: URL) async throws -> UIImage
    func saveImageToCache(uiImage: UIImage, url: URL) throws
    func fetchImageFromCache(url: URL) throws -> UIImage?
}
