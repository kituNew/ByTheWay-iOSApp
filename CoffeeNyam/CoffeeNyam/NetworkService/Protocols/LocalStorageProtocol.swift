//
//  LocalStorageProtocol.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 21.04.2026.
//

protocol LocalStorageProtocol {
    func save<T: Encodable>(_ value: T, forKey key: String, storageType: StorageType) throws
    func fetch<T: Decodable>(forKey key: String, storageType: StorageType) throws -> T?
    func remove(forKey key: String, storageType: StorageType) throws
    func clear(storageType: StorageType) throws
}
