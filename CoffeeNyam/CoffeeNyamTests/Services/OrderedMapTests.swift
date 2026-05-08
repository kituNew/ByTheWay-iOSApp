//
//  OrderedMapTests.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

import XCTest
@testable import CoffeeNyam

final class OrderedMapTests: XCTestCase {

    func test_emptyMap_hasZeroCountAndIsEmpty() {
        let map = OrderedMap<String, Int>()

        XCTAssertEqual(map.count, 0)
        XCTAssertTrue(map.isEmpty)
        XCTAssertEqual(map.keys, [])
        XCTAssertEqual(map.values, [])
    }

    func test_dictionaryLiteral_preservesInsertionOrder() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        XCTAssertEqual(map.keys, ["a", "b", "c"])
        XCTAssertEqual(map.values, [1, 2, 3])
        XCTAssertEqual(map.count, 3)
    }

    func test_subscript_setNewKey_appendsKey() {
        var map = OrderedMap<String, Int>()

        map["coffee"] = 1
        map["tea"] = 2

        XCTAssertEqual(map.keys, ["coffee", "tea"])
        XCTAssertEqual(map.values, [1, 2])
    }

    func test_subscript_updateExistingKey_doesNotDuplicateOrder() {
        var map: OrderedMap<String, Int> = [
            "coffee": 1,
            "tea": 2
        ]

        map["coffee"] = 10

        XCTAssertEqual(map.keys, ["coffee", "tea"])
        XCTAssertEqual(map.values, [10, 2])
        XCTAssertEqual(map.count, 2)
    }

    func test_subscript_setNil_removesKeyFromDictionaryAndOrder() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        map["b"] = nil

        XCTAssertEqual(map.keys, ["a", "c"])
        XCTAssertEqual(map.values, [1, 3])
        XCTAssertNil(map["b"])
        XCTAssertEqual(map.count, 2)
    }

    func test_defaultSubscript_insertsDefaultOnlyOnce() {
        var map = OrderedMap<String, Int>()

        map["coffee", default: 0] += 1
        map["coffee", default: 0] += 1

        XCTAssertEqual(map["coffee"], 2)
        XCTAssertEqual(map.keys, ["coffee"])
        XCTAssertEqual(map.count, 1)
    }

    func test_defaultSubscript_setter_appendsOnlyForNewKey() {
        var map: OrderedMap<String, Int> = [
            "coffee": 1
        ]

        map["coffee", default: 0] = 5
        map["tea", default: 0] = 2

        XCTAssertEqual(map.keys, ["coffee", "tea"])
        XCTAssertEqual(map.values, [5, 2])
    }

    func test_updateValue_forNewKey_returnsNilAndAppends() {
        var map = OrderedMap<String, Int>()

        let oldValue = map.updateValue(5, forKey: "x")

        XCTAssertNil(oldValue)
        XCTAssertEqual(map["x"], 5)
        XCTAssertEqual(map.keys, ["x"])
    }

    func test_updateValue_forExistingKey_returnsOldValueAndKeepsOrder() {
        var map: OrderedMap<String, Int> = [
            "x": 1,
            "y": 2
        ]

        let oldValue = map.updateValue(10, forKey: "x")

        XCTAssertEqual(oldValue, 1)
        XCTAssertEqual(map["x"], 10)
        XCTAssertEqual(map.keys, ["x", "y"])
    }

    func test_removeAll_clearsMap() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]

        map.removeAll()

        XCTAssertTrue(map.isEmpty)
        XCTAssertEqual(map.count, 0)
        XCTAssertEqual(map.keys, [])
        XCTAssertEqual(map.values, [])
    }

    func test_sequenceIteration_followsInsertionOrder() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        let pairs = Array(map)

        XCTAssertEqual(pairs.count, 3)
        XCTAssertEqual(pairs[0].key, "a")
        XCTAssertEqual(pairs[0].value, 1)
        XCTAssertEqual(pairs[1].key, "b")
        XCTAssertEqual(pairs[1].value, 2)
        XCTAssertEqual(pairs[2].key, "c")
        XCTAssertEqual(pairs[2].value, 3)
    }

    func test_collectionSubscript_returnsElementAtPosition() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        XCTAssertEqual(map[0].key, "a")
        XCTAssertEqual(map[0].value, 1)
        XCTAssertEqual(map[1].key, "b")
        XCTAssertEqual(map[1].value, 2)
        XCTAssertEqual(map[2].key, "c")
        XCTAssertEqual(map[2].value, 3)
    }

    func test_filter_preservesOrderOfIncludedElements() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3,
            "d": 4
        ]

        let filtered = map.filter { $0.value % 2 == 0 }

        XCTAssertEqual(filtered.keys, ["b", "d"])
        XCTAssertEqual(filtered.values, [2, 4])
    }

    func test_mapValues_transformsValuesAndPreservesOrder() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        let mapped = map.mapValues { "\($0)x" }

        XCTAssertEqual(mapped.keys, ["a", "b", "c"])
        XCTAssertEqual(mapped.values, ["1x", "2x", "3x"])
    }

    func test_compactMapValues_removesNilResultsAndPreservesOrder() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3,
            "d": 4
        ]

        let compacted = map.compactMapValues { value in
            value % 2 == 0 ? value * 10 : nil
        }

        XCTAssertEqual(compacted.keys, ["b", "d"])
        XCTAssertEqual(compacted.values, [20, 40])
    }

    func test_map_returnsArrayInInsertionOrder() {
        let map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        let result = map.map { key, value in "\(key)=\(value)" }

        XCTAssertEqual(result, ["a=1", "b=2", "c=3"])
    }

    func test_replace_sameKey_updatesValueWithoutMovingPosition() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        let didReplace = map.replace(key: "b", with: ("b", 20))

        XCTAssertTrue(didReplace)
        XCTAssertEqual(map.keys, ["a", "b", "c"])
        XCTAssertEqual(map.values, [1, 20, 3])
    }

    func test_replace_missingKey_returnsFalseAndDoesNothing() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]

        let didReplace = map.replace(key: "x", with: ("y", 10))

        XCTAssertFalse(didReplace)
        XCTAssertEqual(map.keys, ["a", "b"])
        XCTAssertEqual(map.values, [1, 2])
    }

    func test_replace_withNewKey_keepsOriginalPosition() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3
        ]

        let didReplace = map.replace(key: "b", with: ("x", 20))

        XCTAssertTrue(didReplace)
        XCTAssertEqual(map.keys, ["a", "x", "c"])
        XCTAssertEqual(map.values, [1, 20, 3])
        XCTAssertNil(map["b"])
        XCTAssertEqual(map["x"], 20)
    }

    func test_replace_withExistingKey_removesPreviousOccurrenceAndKeepsNewPosition() {
        var map: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2,
            "c": 3,
            "d": 4
        ]

        let didReplace = map.replace(key: "c", with: ("a", 100))

        XCTAssertTrue(didReplace)
        XCTAssertEqual(map.keys, ["b", "a", "d"])
        XCTAssertEqual(map.values, [2, 100, 4])
        XCTAssertNil(map["c"])
        XCTAssertEqual(map["a"], 100)
        XCTAssertEqual(map.count, 3)
    }

    func test_add_helper_incrementsIntegerValues() {
        var map = OrderedMap<String, Int>()

        map.add("coffee")
        map.add("coffee")
        map.add("tea", count: 3)

        XCTAssertEqual(map["coffee"], 2)
        XCTAssertEqual(map["tea"], 3)
        XCTAssertEqual(map.keys, ["coffee", "tea"])
    }

    func test_equatable_equalContentAndOrder_isEqual() {
        let lhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]
        let rhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]

        XCTAssertEqual(lhs, rhs)
    }

    func test_equatable_samePairsDifferentOrder_isNotEqual() {
        let lhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]
        let rhs: OrderedMap<String, Int> = [
            "b": 2,
            "a": 1
        ]

        XCTAssertNotEqual(lhs, rhs)
    }

    func test_equatable_sameOrderDifferentValues_isNotEqual() {
        let lhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]
        let rhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 20
        ]

        XCTAssertNotEqual(lhs, rhs)
    }

    func test_hashable_equalMaps_haveEqualHashes() {
        let lhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]
        let rhs: OrderedMap<String, Int> = [
            "a": 1,
            "b": 2
        ]

        XCTAssertEqual(lhs.hashValue, rhs.hashValue)
    }
}
