//
//  PickupTimeOption.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.03.2026.
//

import Foundation

struct PickupTimeOption: Hashable, Identifiable {
    enum Kind: Hashable {
        case asap
        case scheduled
    }

    let kind: Kind
    let date: Date

    var id: String {
        "\(kind)-\(Int(date.timeIntervalSince1970))"
    }

    var titleForRow: String {
        switch kind {
        case .asap:
            return "Как можно скорее (\(Self.timeFormatter.string(from: date)))"
        case .scheduled:
            return Self.timeFormatter.string(from: date)
        }
    }

    var titleForCollapsedState: String {
        switch kind {
        case .asap:
            return "Как можно скорее"
        case .scheduled:
            return Self.timeFormatter.string(from: date)
        }
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}
