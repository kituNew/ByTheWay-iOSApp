//
//  OrderedMap.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 01.11.2025.
//

import Foundation

public struct OrderedMap<Key: Hashable, Value: Hashable>: ExpressibleByDictionaryLiteral, Sequence, Hashable, Identifiable, Equatable {
    public var id = UUID()
    private var dict: [Key: Value] = [:]
    private var order: [Key] = []

    public init() {}
    public init(dictionaryLiteral elements: (Key, Value)...) {
        for (k, v) in elements { self[k] = v }
    }
    
    public func hash(into hasher: inout Hasher) {
        for key in order {
            hasher.combine(key)
            hasher.combine(dict[key]!)
        }
    }
    
    public static func == (lhs: OrderedMap<Key, Value>, rhs: OrderedMap<Key, Value>) -> Bool {
        lhs.order == rhs.order &&
        lhs.order.allSatisfy { lhs.dict[$0] == rhs.dict[$0] }
    }

    public var count: Int { dict.count }
    public var isEmpty: Bool { dict.isEmpty }
    public var keys: [Key] { order.filter { dict[$0] != nil } }
    public var values: [Value] { keys.compactMap { dict[$0] } }

    public subscript(key: Key) -> Value? {
        get { dict[key] }
        set {
            if let value = newValue {
                if dict.updateValue(value, forKey: key) == nil {
                    order.append(key)
                }
            } else {
                if dict.removeValue(forKey: key) != nil,
                   let i = order.firstIndex(of: key) {
                    order.remove(at: i)
                }
            }
        }
    }

    public subscript(key: Key, default defaultValue: @autoclosure () -> Value) -> Value {
        mutating get {
            if let v = dict[key] { return v }
            let v = defaultValue()
            dict[key] = v
            order.append(key)
            return v
        }
        set {
            if dict.updateValue(newValue, forKey: key) == nil {
                order.append(key)
            }
        }
    }

    @discardableResult
    public mutating func updateValue(_ value: Value, forKey key: Key) -> Value? {
        let old = dict.updateValue(value, forKey: key)
        if old == nil { order.append(key) }
        return old
    }

    public mutating func removeAll(keepingCapacity keep: Bool = false) {
        dict.removeAll(keepingCapacity: keep)
        order.removeAll(keepingCapacity: keep)
    }

    public typealias Element = (key: Key, value: Value)

    public func makeIterator() -> AnyIterator<Element> {
        var i = 0
        return AnyIterator {
            while i < order.count {
                let k = order[i]; i += 1
                if let v = dict[k] { return (k, v) }
            }
            return nil
        }
    }


    public func filter(_ isIncluded: (Element) throws -> Bool) rethrows -> OrderedMap {
        var result = OrderedMap()
        for pair in self {
            if try isIncluded(pair) { result[pair.key] = pair.value }
        }
        return result
    }

    public func mapValues<T>(_ transform: (Value) throws -> T) rethrows -> OrderedMap<Key, T> {
        var result = OrderedMap<Key, T>()
        for (k, v) in self {
            try result.updateValue(transform(v), forKey: k)
        }
        return result
    }

    public func compactMapValues<T>(_ transform: (Value) throws -> T?) rethrows -> OrderedMap<Key, T> {
        var result = OrderedMap<Key, T>()
        for (k, v) in self {
            if let nv = try transform(v) {
                result.updateValue(nv, forKey: k)
            }
        }
        return result
    }

    public func map<T>(_ transform: (Key, Value) throws -> T) rethrows -> [T] {
        var arr: [T] = []
        arr.reserveCapacity(count)
        for (k, v) in self { arr.append(try transform(k, v)) }
        return arr
    }
    
    @discardableResult
    public mutating func replace(key oldKey: Key, with newPair: (Key, Value)) -> Bool {
        guard let index = order.firstIndex(of: oldKey) else { return false }
        var pos = index
        let (newKey, newValue) = newPair

        // если ключ не меняется — просто обновляем значение
        if oldKey == newKey {
            dict[oldKey] = newValue
            return true
        }

        // если новый ключ уже есть где-то — удалим его прежнюю позицию
        if let existing = order.firstIndex(of: newKey) {
            order.remove(at: existing)
            if existing < pos { pos -= 1 } // сдвиг индекса при удалении слева
        }

        // заменяем ключ в order на той же позиции
        order[pos] = newKey

        // обновляем словарь: убираем старый ключ и ставим новое значение
        dict.removeValue(forKey: oldKey)
        dict[newKey] = newValue

        return true
    }
}

extension OrderedMap: Collection {
    public typealias Index = Int

    public var startIndex: Index { 0 }
    public var endIndex: Index { order.count }
    public func index(after i: Index) -> Index { i + 1 }

    public subscript(position: Index) -> Element {
        let k = order[position]
        return (k, dict[k]!)
    }
}

extension OrderedMap where Value == Int {
    public mutating func add(_ key: Key, count: Int = 1) {
        self[key, default: 0] += count
    }
}
