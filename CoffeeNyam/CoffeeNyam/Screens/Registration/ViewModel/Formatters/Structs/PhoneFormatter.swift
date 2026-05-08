//
//  PhoneFormatter.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

struct PhoneFormatter: Formatter {
    func format(_ raw: String) -> String {
        if raw.count == 2 || raw.count == 0 {
            return ""
        }

        var digitsOnly = raw.filter { $0.isNumber }

        if digitsOnly.hasPrefix("7") || digitsOnly.hasPrefix("8") {
            digitsOnly.removeFirst()
        }

        if digitsOnly.count > 10 {
            digitsOnly = String(digitsOnly.prefix(10))
        }

        var formattedNumber = "+7 "

        if digitsOnly.count >= 3 {
            formattedNumber += "(\(digitsOnly.prefix(3))"
            digitsOnly.removeFirst(3)
        } else if digitsOnly.count > 0 {
            formattedNumber += "(\(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 3 {
            formattedNumber += ") \(digitsOnly.prefix(3))"
            digitsOnly.removeFirst(3)
        } else if digitsOnly.count > 0 {
            formattedNumber += ") \(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 2 {
            formattedNumber += "-\(digitsOnly.prefix(2))"
            digitsOnly.removeFirst(2)
        } else if digitsOnly.count > 0 {
            formattedNumber += "-\(digitsOnly)"
            digitsOnly.removeAll()
        }

        if digitsOnly.count >= 2 {
            formattedNumber += "-\(digitsOnly.prefix(2))"
        } else if digitsOnly.count > 0 {
            formattedNumber += "-\(digitsOnly)"
        }

        return formattedNumber
    }
}
