//
//  MenuManager.swift
//  FamilyMealPlanner
//

import Foundation
import SwiftUI

@MainActor
class MenuManager: ObservableObject {
    @Published var dishes: [Dish] = []
    @Published var currentMenu: WeeklyMenu?
    @Published var isGenerating = false
    @Published var error: String?

    private let cloudKit = CloudKitManager.shared

    init() {
        Task {
            await loadDishes()
        }
    }

    func loadDishes() async {
        do {
            dishes = try await cloudKit.fetchDishes()
        } catch {
            self.error = "Failed to load dishes: \(error.localizedDescription)"
        }
    }

    func addDish(_ dish: Dish) async {
        do {
            try await cloudKit.saveDish(dish)
            dishes.append(dish)
        } catch {
            self.error = "Failed to add dish: \(error.localizedDescription)"
        }
    }

    func updateDish(_ dish: Dish) async {
        do {
            try await cloudKit.saveDish(dish)
            if let index = dishes.firstIndex(where: { $0.id == dish.id }) {
                dishes[index] = dish
            }
        } catch {
            self.error = "Failed to update dish: \(error.localizedDescription)"
        }
    }

    func deleteDish(_ dish: Dish) async {
        do {
            try await cloudKit.deleteDish(dish)
            dishes.removeAll { $0.id == dish.id }
        } catch {
            self.error = "Failed to delete dish: \(error.localizedDescription)"
        }
    }

    // MARK: - Menu Generation

    func generateWeeklyMenu(
        familyMembers: [FamilyMember],
        preferences: FamilyPreferences
    ) async {
        isGenerating = true
        defer { isGenerating = false }

        let weekStart = Date().startOfWeek()
        var meals: [DayMeal] = []
        var meatDishCount = 0

        let days = DayMeal.DayOfWeek.allCases

        for day in days {
            guard let selectedDish = selectDish(
                from: dishes,
                meatDishCount: &meatDishCount,
                preferences: preferences,
                familyMembers: familyMembers
            ) else {
                continue
            }

            let compatibility = calculateCompatibility(
                dish: selectedDish,
                familyMembers: familyMembers,
                preferences: preferences
            )

            let assignedCook = assignCook(
                dish: selectedDish,
                familyMembers: familyMembers
            )

            let meal = DayMeal(
                day: day,
                dish: selectedDish,
                assignedCook: assignedCook,
                memberCompatibility: compatibility
            )

            meals.append(meal)
        }

        currentMenu = WeeklyMenu(weekStartDate: weekStart, meals: meals)
    }

    private func selectDish(
        from dishes: [Dish],
        meatDishCount: inout Int,
        preferences: FamilyPreferences,
        familyMembers: [FamilyMember]
    ) -> Dish? {
        var eligibleDishes = dishes

        // Filter by family preferences
        if preferences.isVeganFamily {
            eligibleDishes = eligibleDishes.filter { $0.isVegan }
        } else if preferences.isVegetarianFamily {
            eligibleDishes = eligibleDishes.filter { $0.isVegetarian }
        }

        // Filter by meat count
        if meatDishCount >= preferences.maxMeatDishesPerWeek {
            eligibleDishes = eligibleDishes.filter { !$0.hasMeat }
        }

        // Prefer seasonal if requested
        if preferences.preferSeasonalVegetables {
            let seasonal = eligibleDishes.filter { $0.isSeasonal && $0.season == Dish.Season.current }
            if !seasonal.isEmpty {
                eligibleDishes = seasonal
            }
        }

        // Filter by cooking time preference
        switch preferences.cookingTimePreference {
        case .quick:
            eligibleDishes = eligibleDishes.filter { $0.preparationTime <= 30 }
        case .moderate:
            eligibleDishes = eligibleDishes.filter { $0.preparationTime <= 60 }
        case .relaxed, .mixed:
            break
        }

        guard let selectedDish = eligibleDishes.randomElement() else {
            return dishes.randomElement()
        }

        if selectedDish.hasMeat {
            meatDishCount += 1
        }

        return selectedDish
    }

    private func calculateCompatibility(
        dish: Dish,
        familyMembers: [FamilyMember],
        preferences: FamilyPreferences
    ) -> [MemberCompatibility] {
        familyMembers.map { member in
            var score: Double = 1.0
            var issues: [String] = []

            // Check dietary restrictions
            for restriction in member.dietaryRestrictions {
                switch restriction {
                case .vegan:
                    if !dish.isVegan {
                        score -= 0.5
                        issues.append("Not vegan")
                    }
                case .vegetarian:
                    if !dish.isVegetarian {
                        score -= 0.5
                        issues.append("Not vegetarian")
                    }
                default:
                    break
                }
            }

            // Check dislikes
            let dishIngredients = dish.ingredients.map { $0.lowercased() }
            for dislike in member.dislikes {
                if dishIngredients.contains(where: { $0.contains(dislike.lowercased()) }) {
                    score -= 0.3
                    issues.append("Contains \(dislike)")
                }
            }

            // Check if category matches favorites
            if member.favoriteCategories.contains(dish.category) {
                score += 0.2
            }

            // Check if ingredients match tastes
            for taste in member.tastes {
                if dishIngredients.contains(where: { $0.contains(taste.lowercased()) }) {
                    score += 0.1
                }
            }

            score = max(0.0, min(1.0, score))

            return MemberCompatibility(
                memberId: member.id,
                memberName: member.name,
                compatibilityScore: score,
                issues: issues,
                willLike: score >= 0.6
            )
        }
    }

    private func assignCook(
        dish: Dish,
        familyMembers: [FamilyMember]
    ) -> String? {
        let eligibleCooks = familyMembers.filter { member in
            switch dish.difficultyLevel {
            case .easy:
                return true
            case .medium:
                return member.cookingSkills != .beginner
            case .hard:
                return member.cookingSkills == .advanced || member.cookingSkills == .expert
            }
        }

        return eligibleCooks.randomElement()?.id
    }
}

extension Date {
    func startOfWeek() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
}
