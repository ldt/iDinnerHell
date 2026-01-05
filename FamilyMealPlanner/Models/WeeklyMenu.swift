//
//  WeeklyMenu.swift
//  FamilyMealPlanner
//

import Foundation
import CloudKit

struct WeeklyMenu: Identifiable, Codable {
    var id: String
    var weekStartDate: Date
    var meals: [DayMeal]
    var generatedAt: Date
    var recordName: String?

    init(id: String = UUID().uuidString,
         weekStartDate: Date = Date(),
         meals: [DayMeal] = [],
         recordName: String? = nil) {
        self.id = id
        self.weekStartDate = weekStartDate
        self.meals = meals
        self.generatedAt = Date()
        self.recordName = recordName
    }

    var groceryList: [GroceryItem] {
        var items: [String: GroceryItem] = [:]

        for meal in meals {
            for ingredient in meal.dish.ingredients {
                let key = ingredient.lowercased()
                if let existing = items[key] {
                    items[key] = GroceryItem(
                        name: ingredient,
                        quantity: existing.quantity + 1,
                        isChecked: existing.isChecked
                    )
                } else {
                    items[key] = GroceryItem(name: ingredient, quantity: 1)
                }
            }
        }

        return Array(items.values).sorted { $0.name < $1.name }
    }
}

struct DayMeal: Identifiable, Codable, Hashable {
    var id: String
    var day: DayOfWeek
    var dish: Dish
    var assignedCook: String? // Family member ID
    var memberCompatibility: [MemberCompatibility]
    var notes: String

    init(id: String = UUID().uuidString,
         day: DayOfWeek,
         dish: Dish,
         assignedCook: String? = nil,
         memberCompatibility: [MemberCompatibility] = [],
         notes: String = "") {
        self.id = id
        self.day = day
        self.dish = dish
        self.assignedCook = assignedCook
        self.memberCompatibility = memberCompatibility
        self.notes = notes
    }

    enum DayOfWeek: String, Codable, CaseIterable {
        case monday = "Monday"
        case tuesday = "Tuesday"
        case wednesday = "Wednesday"
        case thursday = "Thursday"
        case friday = "Friday"
        case saturday = "Saturday"
        case sunday = "Sunday"
    }
}

struct MemberCompatibility: Identifiable, Codable, Hashable {
    var id: String
    var memberId: String
    var memberName: String
    var compatibilityScore: Double // 0.0 to 1.0
    var issues: [String]
    var willLike: Bool

    init(id: String = UUID().uuidString,
         memberId: String,
         memberName: String,
         compatibilityScore: Double,
         issues: [String] = [],
         willLike: Bool = true) {
        self.id = id
        self.memberId = memberId
        self.memberName = memberName
        self.compatibilityScore = compatibilityScore
        self.issues = issues
        self.willLike = willLike
    }
}

struct GroceryItem: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var quantity: Int
    var isChecked: Bool

    init(id: String = UUID().uuidString,
         name: String,
         quantity: Int = 1,
         isChecked: Bool = false) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.isChecked = isChecked
    }
}
