//
//  FamilyPreferences.swift
//  FamilyMealPlanner
//

import Foundation
import CloudKit

struct FamilyPreferences: Codable {
    var id: String
    var isVeganFamily: Bool
    var isVegetarianFamily: Bool
    var maxMeatDishesPerWeek: Int
    var preferSeasonalVegetables: Bool
    var budgetLevel: BudgetLevel
    var preferredMealTypes: [MealType]
    var avoidIngredients: [String]
    var cookingTimePreference: CookingTimePreference
    var recordName: String?

    enum BudgetLevel: String, Codable, CaseIterable {
        case budget = "Budget"
        case moderate = "Moderate"
        case premium = "Premium"
    }

    enum MealType: String, Codable, CaseIterable {
        case breakfast = "Breakfast"
        case lunch = "Lunch"
        case dinner = "Dinner"
        case snack = "Snack"
    }

    enum CookingTimePreference: String, Codable, CaseIterable {
        case quick = "Quick (< 30 min)"
        case moderate = "Moderate (30-60 min)"
        case relaxed = "Relaxed (> 60 min)"
        case mixed = "Mixed"
    }

    init(id: String = UUID().uuidString,
         isVeganFamily: Bool = false,
         isVegetarianFamily: Bool = false,
         maxMeatDishesPerWeek: Int = 7,
         preferSeasonalVegetables: Bool = true,
         budgetLevel: BudgetLevel = .moderate,
         preferredMealTypes: [MealType] = [.dinner],
         avoidIngredients: [String] = [],
         cookingTimePreference: CookingTimePreference = .moderate,
         recordName: String? = nil) {
        self.id = id
        self.isVeganFamily = isVeganFamily
        self.isVegetarianFamily = isVegetarianFamily
        self.maxMeatDishesPerWeek = maxMeatDishesPerWeek
        self.preferSeasonalVegetables = preferSeasonalVegetables
        self.budgetLevel = budgetLevel
        self.preferredMealTypes = preferredMealTypes
        self.avoidIngredients = avoidIngredients
        self.cookingTimePreference = cookingTimePreference
        self.recordName = recordName
    }

    // Convert to CloudKit record
    func toCloudKitRecord() -> CKRecord {
        let record: CKRecord
        if let recordName = recordName {
            let recordID = CKRecord.ID(recordName: recordName)
            record = CKRecord(recordType: "FamilyPreferences", recordID: recordID)
        } else {
            record = CKRecord(recordType: "FamilyPreferences")
        }

        record["id"] = id as CKRecordValue
        record["isVeganFamily"] = isVeganFamily ? 1 : 0
        record["isVegetarianFamily"] = isVegetarianFamily ? 1 : 0
        record["maxMeatDishesPerWeek"] = maxMeatDishesPerWeek as CKRecordValue
        record["preferSeasonalVegetables"] = preferSeasonalVegetables ? 1 : 0
        record["budgetLevel"] = budgetLevel.rawValue as CKRecordValue
        record["preferredMealTypes"] = preferredMealTypes.map { $0.rawValue } as CKRecordValue
        record["avoidIngredients"] = avoidIngredients as CKRecordValue
        record["cookingTimePreference"] = cookingTimePreference.rawValue as CKRecordValue

        return record
    }

    // Create from CloudKit record
    static func fromCloudKitRecord(_ record: CKRecord) -> FamilyPreferences? {
        guard let id = record["id"] as? String else {
            return nil
        }

        let isVeganFamily = (record["isVeganFamily"] as? Int ?? 0) == 1
        let isVegetarianFamily = (record["isVegetarianFamily"] as? Int ?? 0) == 1
        let maxMeatDishesPerWeek = record["maxMeatDishesPerWeek"] as? Int ?? 7
        let preferSeasonalVegetables = (record["preferSeasonalVegetables"] as? Int ?? 1) == 1

        let budgetRaw = record["budgetLevel"] as? String ?? BudgetLevel.moderate.rawValue
        let budgetLevel = BudgetLevel(rawValue: budgetRaw) ?? .moderate

        let mealTypesRaw = record["preferredMealTypes"] as? [String] ?? []
        let preferredMealTypes = mealTypesRaw.compactMap { MealType(rawValue: $0) }

        let avoidIngredients = record["avoidIngredients"] as? [String] ?? []

        let cookingTimeRaw = record["cookingTimePreference"] as? String ?? CookingTimePreference.moderate.rawValue
        let cookingTimePreference = CookingTimePreference(rawValue: cookingTimeRaw) ?? .moderate

        return FamilyPreferences(
            id: id,
            isVeganFamily: isVeganFamily,
            isVegetarianFamily: isVegetarianFamily,
            maxMeatDishesPerWeek: maxMeatDishesPerWeek,
            preferSeasonalVegetables: preferSeasonalVegetables,
            budgetLevel: budgetLevel,
            preferredMealTypes: preferredMealTypes.isEmpty ? [.dinner] : preferredMealTypes,
            avoidIngredients: avoidIngredients,
            cookingTimePreference: cookingTimePreference,
            recordName: record.recordID.recordName
        )
    }
}
