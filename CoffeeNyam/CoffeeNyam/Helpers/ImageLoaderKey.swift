//
//  ImageLoaderKey.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import SwiftUI
import UIKit

typealias ImageLoader = (URL) async throws -> UIImage?

private struct ImageLoaderKey: EnvironmentKey {
    static let defaultValue: ImageLoader = { _ in nil }
}

extension EnvironmentValues {
    var imageLoader: ImageLoader {
        get { self[ImageLoaderKey.self] }
        set { self[ImageLoaderKey.self] = newValue }
    }
}
