//
//  Kid.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import Foundation

struct Kid: Identifiable, Codable, Equatable {
    let id: UUID
    let kidId: String
    let kidName: String
    let kidAge: String
    let allergy: String
    let address: String
    let mobileNumber: String
    let isVegetarian: Bool
    var isActive: Bool

    init(
        id: UUID,
        kidId: String,
        kidName: String,
        kidAge: String,
        allergy: String,
        address: String,
        mobileNumber: String,
        isVegetarian: Bool,
        isActive: Bool = false
    ) {
        self.id = id
        self.kidId = kidId
        self.kidName = kidName
        self.kidAge = kidAge
        self.allergy = allergy
        self.address = address
        self.mobileNumber = mobileNumber
        self.isVegetarian = isVegetarian
        self.isActive = isActive
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case kidId
        case kidName
        case kidAge
        case allergy
        case address
        case mobileNumber
        case isVegetarian
        case isActive
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        kidId = try container.decode(String.self, forKey: .kidId)
        kidName = try container.decode(String.self, forKey: .kidName)
        kidAge = try container.decode(String.self, forKey: .kidAge)
        allergy = try container.decode(String.self, forKey: .allergy)
        address = try container.decode(String.self, forKey: .address)
        mobileNumber = try container.decode(String.self, forKey: .mobileNumber)
        isVegetarian = try container.decodeIfPresent(Bool.self, forKey: .isVegetarian) ?? false
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kidId, forKey: .kidId)
        try container.encode(kidName, forKey: .kidName)
        try container.encode(kidAge, forKey: .kidAge)
        try container.encode(allergy, forKey: .allergy)
        try container.encode(address, forKey: .address)
        try container.encode(mobileNumber, forKey: .mobileNumber)
        try container.encode(isVegetarian, forKey: .isVegetarian)
        try container.encode(isActive, forKey: .isActive)
    }
}
