//
//  PhoneValidator.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import Foundation

struct PhoneValidator: Validator {
    func isValid(_ phone: String) -> Bool {
        let regex = "^\\+7 \\(\\d{3}\\) \\d{3}-\\d{2}-\\d{2}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: phone)
    }
}
