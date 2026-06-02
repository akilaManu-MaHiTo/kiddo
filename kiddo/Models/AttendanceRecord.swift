//
//  AttendanceRecord.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/23/26.
//

import Foundation

struct AttendanceRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let attendanceDate: String
    let kidId: String
    let kidName: String
    let kidAllergy: String
    let isVegetarian: Bool

    init(
        id: UUID,
        attendanceDate: String,
        kidId: String,
        kidName: String,
        kidAllergy: String,
        isVegetarian: Bool
    ) {
        self.id = id
        self.attendanceDate = attendanceDate
        self.kidId = kidId
        self.kidName = kidName
        self.kidAllergy = kidAllergy
        self.isVegetarian = isVegetarian
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case attendanceDate
        case kidId
        case kidName
        case kidAllergy
        case isVegetarian
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        attendanceDate = try container.decode(String.self, forKey: .attendanceDate)
        kidId = try container.decode(String.self, forKey: .kidId)
        kidName = try container.decode(String.self, forKey: .kidName)
        kidAllergy = try container.decode(String.self, forKey: .kidAllergy)
        isVegetarian = try container.decodeIfPresent(Bool.self, forKey: .isVegetarian) ?? false
    }
}
