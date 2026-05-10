//
//  SingleUseTask.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 09.05.2026.
//

actor SingleUseTask {
    private var refreshTask: Task<Void, Error>?

    func refresh(
        operation: @escaping () async throws -> Void
    ) async throws {
        if let refreshTask {
            try await refreshTask.value
            return
        }

        let task = Task {
            try await operation()
        }

        refreshTask = task

        do {
            try await task.value
            refreshTask = nil
        } catch {
            refreshTask = nil
            throw error
        }
    }
}
