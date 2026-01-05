//
//  FamilyMember.swift
//  FamilyMealPlanner
//

import Foundation
import CloudKit

struct FamilyMember: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var tastes: [String] // Favorite foods
    var dislikes: [String] // Foods they don't like
    var cookingSkills: CookingSkillLevel
    var dietaryRestrictions: [DietaryRestriction]
    var favoriteCategories: [FoodCategory]
    var avatarEmoji: String
    var createdAt: Date
    var recordName: String? // CloudKit record identifier

    enum CookingSkillLevel: String, Codable, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        case expert = "Expert"
    }

    enum DietaryRestriction: String, Codable, CaseIterable {
        case none = "None"
        case vegetarian = "Vegetarian"
        case vegan = "Vegan"
        case glutenFree = "Gluten-Free"
        case dairyFree = "Dairy-Free"
        case nutFree = "Nut-Free"
        case pescatarian = "Pescatarian"
        case kosher = "Kosher"
        case halal = "Halal"
    }

    enum FoodCategory: String, Codable, CaseIterable {
        case italian = "Italian"
        case asian = "Asian"
        case mexican = "Mexican"
        case mediterranean = "Mediterranean"
        case american = "American"
        case french = "French"
        case indian = "Indian"
        case middleEastern = "Middle Eastern"
        case comfort = "Comfort Food"
        case healthy = "Healthy"
        case spicy = "Spicy"
        case mild = "Mild"
    }

    init(id: String = UUID().uuidString,
         name: String,
         tastes: [String] = [],
         dislikes: [String] = [],
         cookingSkills: CookingSkillLevel = .beginner,
         dietaryRestrictions: [DietaryRestriction] = [.none],
         favoriteCategories: [FoodCategory] = [],
         avatarEmoji: String = "👤",
         recordName: String? = nil) {
        self.id = id
        self.name = name
        self.tastes = tastes
        self.dislikes = dislikes
        self.cookingSkills = cookingSkills
        self.dietaryRestrictions = dietaryRestrictions
        self.favoriteCategories = favoriteCategories
        self.avatarEmoji = avatarEmoji
        self.createdAt = Date()
        self.recordName = recordName
    }

    // Convert to CloudKit record
    func toCloudKitRecord() -> CKRecord {
        let record: CKRecord
        if let recordName = recordName {
            let recordID = CKRecord.ID(recordName: recordName)
            record = CKRecord(recordType: "FamilyMember", recordID: recordID)
        } else {
            record = CKRecord(recordType: "FamilyMember")
        }

        record["id"] = id as CKRecordValue
        record["name"] = name as CKRecordValue
        record["tastes"] = tastes as CKRecordValue
        record["dislikes"] = dislikes as CKRecordValue
        record["cookingSkills"] = cookingSkills.rawValue as CKRecordValue
        record["dietaryRestrictions"] = dietaryRestrictions.map { $0.rawValue } as CKRecordValue
        record["favoriteCategories"] = favoriteCategories.map { $0.rawValue } as CKRecordValue
        record["avatarEmoji"] = avatarEmoji as CKRecordValue
        record["createdAt"] = createdAt as CKRecordValue

        return record
    }

    // Create from CloudKit record
    static func fromCloudKitRecord(_ record: CKRecord) -> FamilyMember? {
        guard let id = record["id"] as? String,
              let name = record["name"] as? String else {
            return nil
        }

        let tastes = record["tastes"] as? [String] ?? []
        let dislikes = record["dislikes"] as? [String] ?? []
        let skillsRaw = record["cookingSkills"] as? String ?? CookingSkillLevel.beginner.rawValue
        let cookingSkills = CookingSkillLevel(rawValue: skillsRaw) ?? .beginner

        let restrictionsRaw = record["dietaryRestrictions"] as? [String] ?? []
        let dietaryRestrictions = restrictionsRaw.compactMap { DietaryRestriction(rawValue: $0) }

        let categoriesRaw = record["favoriteCategories"] as? [String] ?? []
        let favoriteCategories = categoriesRaw.compactMap { FoodCategory(rawValue: $0) }

        let avatarEmoji = record["avatarEmoji"] as? String ?? "👤"

        return FamilyMember(
            id: id,
            name: name,
            tastes: tastes,
            dislikes: dislikes,
            cookingSkills: cookingSkills,
            dietaryRestrictions: dietaryRestrictions.isEmpty ? [.none] : dietaryRestrictions,
            favoriteCategories: favoriteCategories,
            avatarEmoji: avatarEmoji,
            recordName: record.recordID.recordName
        )
    }
}
