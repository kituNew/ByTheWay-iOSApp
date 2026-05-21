//
//  AppLaunchConfiguration.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

import Foundation

enum AppLaunchConfiguration {
    private static let uiTestingArgument = "-coffeeNyamUITesting"
    private static let mockMenuArgument = "-coffeeNyamUseMockMenu"
    private static let authenticationArgument = "-isAuthenticated"
    private static let prefilledPhoneArgument = "-prefilledPhoneNumber"
    private static let uiTestingEnvironmentKey = "COFFEENYAM_UI_TESTING"

    static var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains(uiTestingArgument)
            || ProcessInfo.processInfo.environment[uiTestingEnvironmentKey] == "1"
    }

    static var shouldUseMockMenu: Bool {
        isUITesting || ProcessInfo.processInfo.arguments.contains(mockMenuArgument)
    }

    static var authenticationOverride: Bool? {
        guard isUITesting else { return nil }

        guard let value = argumentValue(after: authenticationArgument) else { return nil }

        switch value.lowercased() {
        case "yes", "true", "1":
            return true
        case "no", "false", "0":
            return false
        default:
            return nil
        }
    }

    static var prefilledPhoneNumber: String? {
        guard isUITesting else { return nil }
        return argumentValue(after: prefilledPhoneArgument)
    }

    private static func argumentValue(after argument: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard
            let argumentIndex = arguments.firstIndex(of: argument),
            arguments.indices.contains(argumentIndex + 1)
        else {
            return nil
        }
        return arguments[argumentIndex + 1]
    }
}

extension AppLaunchConfiguration {
    
    static func setMockTockenForUITests(tokenViewModel: TokenViewModelProtocol, appSessionStore: AppSessionStoreProtocol) {
        if let authenticationOverride = AppLaunchConfiguration.authenticationOverride {
            appSessionStore.isAuthenticated = authenticationOverride
            if authenticationOverride {
                tokenViewModel.setToken("any.eyJ1c2VyX2lkIjoiNTUwZTg0MDAtZTI5Yi00MWQ0LWE3MTYtNDQ2NjU1NDQwMDAwIn0.any")
            } else {
                tokenViewModel.deliteToken()
            }
        }
    }
    
}

