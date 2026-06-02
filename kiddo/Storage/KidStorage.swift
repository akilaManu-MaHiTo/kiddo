//
//  KidStorage.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import Foundation

enum KidStorage {
    private static let storageKey = "kids.storage.v1"

    static func load() -> [Kid] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return []
        }
        return (try? JSONDecoder().decode([Kid].self, from: data)) ?? []
    }

    static func save(_ kids: [Kid]) {
        guard let data = try? JSONEncoder().encode(kids) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
