//
//  AppSessionStore.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import Foundation

final class AppSessionStore: AppSessionStoreProtocol {
    private let defaults: UserDefaults
    private let isAuthenticatedKey = "isAuthenticated"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var isAuthenticated: Bool {
        get { defaults.bool(forKey: isAuthenticatedKey) }
        set { defaults.set(newValue, forKey: isAuthenticatedKey) }
    }
}
