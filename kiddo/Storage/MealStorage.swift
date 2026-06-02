//
//  MealStorage.swift
//  kiddo
//
//  Created by Supun Liyanage on 6/2/26.
//

import Foundation

enum MealStorage {
    private static let storageKey = "meals.storage.v1"

    static func load() -> [Meal] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return []
        }
        return (try? JSONDecoder().decode([Meal].self, from: data)) ?? []
    }

    static func save(_ meals: [Meal]) {
        guard let data = try? JSONEncoder().encode(meals) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}