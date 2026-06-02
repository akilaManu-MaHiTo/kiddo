//
//  Meal.swift
//  kiddo
//
//  Created by Supun Liyanage on 6/2/26.
//

import Foundation

struct Meal: Identifiable, Codable, Equatable {
    let id: UUID
    var mealName: String
    var category: String
    var mealDate: Date
    var isServed: Bool

    init(
        id: UUID = UUID(),
        mealName: String,
        category: String,
        mealDate: Date,
        isServed: Bool = false
    ) {
        self.id = id
        self.mealName = mealName
        self.category = category
        self.mealDate = mealDate
        self.isServed = isServed
    }
}