//
//  CodeFormatter.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

struct CodeFormatter: Formatter {
    func format(_ code: String) -> String {
        guard code.count > 4 else {
            return code
        }
        
        return code
    }
}
