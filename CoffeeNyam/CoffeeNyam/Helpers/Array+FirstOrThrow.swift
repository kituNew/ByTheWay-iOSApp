//
//  Array+FirstOrThrow.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 16.05.2026.
//

extension Array {
    func first(orThrow error: @autoclosure () -> Error) throws -> Element {
        guard let first else {
            throw error()
        }

        return first
    }
}
