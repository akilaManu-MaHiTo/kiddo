//
//  AttendanceStorage.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/23/26.
//

import Foundation

enum AttendanceStorage {
    private static let storageKey = "attendance.storage.v1"

    static func load() -> [AttendanceRecord] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return []
        }
        return (try? JSONDecoder().decode([AttendanceRecord].self, from: data)) ?? []
    }

    static func save(_ records: [AttendanceRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
