//
//  Dish.swift
//  FamilyMealPlanner
//

import Foundation
import CloudKit

struct Dish: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var description: String
    var category: FamilyMember.FoodCategory
    var ingredients: [String]
    var hasMeat: Bool
    var isVegan: Bool
    var isVegetarian: Bool
    var isSeasonal: Bool
    var season: Season?
    var difficultyLevel: DifficultyLevel
    var preparationTime: Int // in minutes
    var servings: Int
    var instructions: String
    var tags: [String]
    var createdAt: Date
    var createdBy: String? // Family member ID
    var recordName: String?

    enum Season: String, Codable, CaseIterable {
        case spring = "Spring"
        case summer = "Summer"
        case fall = "Fall"
        case winter = "Winter"
        case allSeasons = "All Seasons"

        static var current: Season {
            let month = Calendar.current.component(.month, from: Date())
            switch month {
            case 3...5: return .spring
            case 6...8: return .summer
            case 9...11: return .fall
            default: return .winter
            }
        }
    }

    enum DifficultyLevel: String, Codable, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }

    init(id: String = UUID().uuidString,
         name: String,
         description: String = "",
         category: FamilyMember.FoodCategory,
         ingredients: [String] = [],
         hasMeat: Bool = false,
         isVegan: Bool = false,
         isVegetarian: Bool = false,
         isSeasonal: Bool = false,
         season: Season? = nil,
         difficultyLevel: DifficultyLevel = .medium,
         preparationTime: Int = 30,
         servings: Int = 4,
         instructions: String = "",
         tags: [String] = [],
         createdBy: String? = nil,
         recordName: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.ingredients = ingredients
        self.hasMeat = hasMeat
        self.isVegan = isVegan
        self.isVegetarian = isVegetarian
        self.isSeasonal = isSeasonal
        self.season = season
        self.difficultyLevel = difficultyLevel
        self.preparationTime = preparationTime
        self.servings = servings
        self.instructions = instructions
        self.tags = tags
        self.createdAt = Date()
        self.createdBy = createdBy
        self.recordName = recordName
    }

    // Convert to CloudKit record
    func toCloudKitRecord() -> CKRecord {
        let record: CKRecord
        if let recordName = recordName {
            let recordID = CKRecord.ID(recordName: recordName)
            record = CKRecord(recordType: "Dish", recordID: recordID)
        } else {
            record = CKRecord(recordType: "Dish")
        }

        record["id"] = id as CKRecordValue
        record["name"] = name as CKRecordValue
        record["description"] = description as CKRecordValue
        record["category"] = category.rawValue as CKRecordValue
        record["ingredients"] = ingredients as CKRecordValue
        record["hasMeat"] = hasMeat ? 1 : 0
        record["isVegan"] = isVegan ? 1 : 0
        record["isVegetarian"] = isVegetarian ? 1 : 0
        record["isSeasonal"] = isSeasonal ? 1 : 0
        record["season"] = season?.rawValue as CKRecordValue?
        record["difficultyLevel"] = difficultyLevel.rawValue as CKRecordValue
        record["preparationTime"] = preparationTime as CKRecordValue
        record["servings"] = servings as CKRecordValue
        record["instructions"] = instructions as CKRecordValue
        record["tags"] = tags as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue
        record["createdBy"] = createdBy as CKRecordValue?

        return record
    }

    // Create from CloudKit record
    static func fromCloudKitRecord(_ record: CKRecord) -> Dish? {
        guard let id = record["id"] as? String,
              let name = record["name"] as? String,
              let categoryRaw = record["category"] as? String,
              let category = FamilyMember.FoodCategory(rawValue: categoryRaw) else {
            return nil
        }

        let description = record["description"] as? String ?? ""
        let ingredients = record["ingredients"] as? [String] ?? []
        let hasMeat = (record["hasMeat"] as? Int ?? 0) == 1
        let isVegan = (record["isVegan"] as? Int ?? 0) == 1
        let isVegetarian = (record["isVegetarian"] as? Int ?? 0) == 1
        let isSeasonal = (record["isSeasonal"] as? Int ?? 0) == 1

        let seasonRaw = record["season"] as? String
        let season = seasonRaw != nil ? Season(rawValue: seasonRaw!) : nil

        let difficultyRaw = record["difficultyLevel"] as? String ?? DifficultyLevel.medium.rawValue
        let difficultyLevel = DifficultyLevel(rawValue: difficultyRaw) ?? .medium

        let preparationTime = record["preparationTime"] as? Int ?? 30
        let servings = record["servings"] as? Int ?? 4
        let instructions = record["instructions"] as? String ?? ""
        let tags = record["tags"] as? [String] ?? []
        let createdBy = record["createdBy"] as? String

        return Dish(
            id: id,
            name: name,
            description: description,
            category: category,
            ingredients: ingredients,
            hasMeat: hasMeat,
            isVegan: isVegan,
            isVegetarian: isVegetarian,
            isSeasonal: isSeasonal,
            season: season,
            difficultyLevel: difficultyLevel,
            preparationTime: preparationTime,
            servings: servings,
            instructions: instructions,
            tags: tags,
            createdBy: createdBy,
            recordName: record.recordID.recordName
        )
    }
}
