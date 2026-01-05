//
//  AIService.swift
//  FamilyMealPlanner
//
//  Integrates with OpenAI or similar GenAI service for dish transformation
//

import Foundation

class AIService {
    static let shared = AIService()

    private let apiKey: String
    private let endpoint = "https://api.openai.com/v1/chat/completions"

    private init() {
        // In production, store this securely in Keychain or use environment variables
        // For now, users need to add their own API key
        self.apiKey = UserDefaults.standard.string(forKey: "OpenAIAPIKey") ?? ""
    }

    func setAPIKey(_ key: String) {
        UserDefaults.standard.set(key, forKey: "OpenAIAPIKey")
    }

    // Transform a user's desired dish into a family-friendly recipe
    func transformDish(
        desiredDish: String,
        familyPreferences: FamilyPreferences,
        familyMembers: [FamilyMember]
    ) async throws -> Dish {
        let prompt = buildPrompt(
            desiredDish: desiredDish,
            preferences: familyPreferences,
            members: familyMembers
        )

        let response = try await callOpenAI(prompt: prompt)
        return try parseDishResponse(response)
    }

    // Get suggestions for dishes based on family preferences
    func getSuggestions(
        count: Int,
        familyPreferences: FamilyPreferences,
        familyMembers: [FamilyMember]
    ) async throws -> [Dish] {
        let prompt = buildSuggestionsPrompt(
            count: count,
            preferences: familyPreferences,
            members: familyMembers
        )

        let response = try await callOpenAI(prompt: prompt)
        return try parseSuggestionsResponse(response)
    }

    private func buildPrompt(
        desiredDish: String,
        preferences: FamilyPreferences,
        members: [FamilyMember]
    ) -> String {
        var prompt = """
        Transform this desired dish into a family-friendly recipe: "\(desiredDish)"

        Family Preferences:
        """

        if preferences.isVeganFamily {
            prompt += "\n- Must be VEGAN"
        } else if preferences.isVegetarianFamily {
            prompt += "\n- Must be VEGETARIAN"
        }

        prompt += "\n- Maximum meat dishes per week: \(preferences.maxMeatDishesPerWeek)"
        prompt += "\n- Prefer seasonal vegetables: \(preferences.preferSeasonalVegetables ? "Yes" : "No")"
        prompt += "\n- Cooking time preference: \(preferences.cookingTimePreference.rawValue)"

        if !preferences.avoidIngredients.isEmpty {
            prompt += "\n- Avoid these ingredients: \(preferences.avoidIngredients.joined(separator: ", "))"
        }

        prompt += "\n\nFamily Members:"
        for member in members {
            prompt += "\n- \(member.name):"
            if !member.tastes.isEmpty {
                prompt += "\n  Likes: \(member.tastes.joined(separator: ", "))"
            }
            if !member.dislikes.isEmpty {
                prompt += "\n  Dislikes: \(member.dislikes.joined(separator: ", "))"
            }
            if !member.dietaryRestrictions.isEmpty && member.dietaryRestrictions != [.none] {
                prompt += "\n  Restrictions: \(member.dietaryRestrictions.map { $0.rawValue }.joined(separator: ", "))"
            }
        }

        prompt += """

        \n\nPlease provide a recipe in the following JSON format:
        {
            "name": "Dish name",
            "description": "Brief description",
            "category": "One of: Italian, Asian, Mexican, Mediterranean, American, French, Indian, Middle Eastern, Comfort Food, Healthy, Spicy, Mild",
            "ingredients": ["ingredient 1", "ingredient 2", ...],
            "hasMeat": true/false,
            "isVegan": true/false,
            "isVegetarian": true/false,
            "isSeasonal": true/false,
            "season": "Spring/Summer/Fall/Winter/All Seasons",
            "difficultyLevel": "Easy/Medium/Hard",
            "preparationTime": minutes as number,
            "servings": 4,
            "instructions": "Step-by-step cooking instructions",
            "tags": ["tag1", "tag2", ...]
        }

        Make sure the recipe accommodates the family preferences and member restrictions as much as possible.
        """

        return prompt
    }

    private func buildSuggestionsPrompt(
        count: Int,
        preferences: FamilyPreferences,
        members: [FamilyMember]
    ) -> String {
        var prompt = """
        Suggest \(count) family-friendly recipes based on these preferences:

        Family Preferences:
        """

        if preferences.isVeganFamily {
            prompt += "\n- Must be VEGAN"
        } else if preferences.isVegetarianFamily {
            prompt += "\n- Must be VEGETARIAN"
        }

        prompt += "\n- Maximum meat dishes per week: \(preferences.maxMeatDishesPerWeek)"
        prompt += "\n- Prefer seasonal vegetables: \(preferences.preferSeasonalVegetables ? "Yes" : "No")"
        prompt += "\n- Current season: \(Dish.Season.current.rawValue)"

        if !preferences.avoidIngredients.isEmpty {
            prompt += "\n- Avoid: \(preferences.avoidIngredients.joined(separator: ", "))"
        }

        prompt += "\n\nFamily Members:"
        for member in members {
            prompt += "\n- \(member.name):"
            if !member.favoriteCategories.isEmpty {
                prompt += " Likes \(member.favoriteCategories.map { $0.rawValue }.joined(separator: ", "))"
            }
        }

        prompt += """

        \n\nReturn ONLY a JSON array of recipes with no additional text:
        [{
            "name": "...",
            "description": "...",
            "category": "...",
            "ingredients": [...],
            "hasMeat": true/false,
            "isVegan": true/false,
            "isVegetarian": true/false,
            "isSeasonal": true/false,
            "season": "...",
            "difficultyLevel": "...",
            "preparationTime": number,
            "servings": 4,
            "instructions": "...",
            "tags": [...]
        }]
        """

        return prompt
    }

    private func callOpenAI(prompt: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw AIError.missingAPIKey
        }

        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4",
            "messages": [
                ["role": "system", "content": "You are a helpful cooking assistant that creates family-friendly recipes."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AIError.invalidResponse
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.parsingFailed
        }

        return content
    }

    private func parseDishResponse(_ response: String) throws -> Dish {
        // Extract JSON from response (in case there's additional text)
        let jsonStart = response.firstIndex(of: "{") ?? response.startIndex
        let jsonEnd = response.lastIndex(of: "}") ?? response.endIndex
        let jsonString = String(response[jsonStart...jsonEnd])

        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw AIError.parsingFailed
        }

        guard let name = json["name"] as? String,
              let categoryStr = json["category"] as? String,
              let category = FamilyMember.FoodCategory(rawValue: categoryStr) else {
            throw AIError.parsingFailed
        }

        let description = json["description"] as? String ?? ""
        let ingredients = json["ingredients"] as? [String] ?? []
        let hasMeat = json["hasMeat"] as? Bool ?? false
        let isVegan = json["isVegan"] as? Bool ?? false
        let isVegetarian = json["isVegetarian"] as? Bool ?? false
        let isSeasonal = json["isSeasonal"] as? Bool ?? false

        let seasonStr = json["season"] as? String
        let season = seasonStr != nil ? Dish.Season(rawValue: seasonStr!) : nil

        let difficultyStr = json["difficultyLevel"] as? String ?? "Medium"
        let difficultyLevel = Dish.DifficultyLevel(rawValue: difficultyStr) ?? .medium

        let preparationTime = json["preparationTime"] as? Int ?? 30
        let servings = json["servings"] as? Int ?? 4
        let instructions = json["instructions"] as? String ?? ""
        let tags = json["tags"] as? [String] ?? []

        return Dish(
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
            tags: tags
        )
    }

    private func parseSuggestionsResponse(_ response: String) throws -> [Dish] {
        // Extract JSON array from response
        let jsonStart = response.firstIndex(of: "[") ?? response.startIndex
        let jsonEnd = response.lastIndex(of: "]") ?? response.endIndex
        let jsonString = String(response[jsonStart...jsonEnd])

        guard let data = jsonString.data(using: .utf8),
              let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            throw AIError.parsingFailed
        }

        var dishes: [Dish] = []

        for json in jsonArray {
            guard let name = json["name"] as? String,
                  let categoryStr = json["category"] as? String,
                  let category = FamilyMember.FoodCategory(rawValue: categoryStr) else {
                continue
            }

            let description = json["description"] as? String ?? ""
            let ingredients = json["ingredients"] as? [String] ?? []
            let hasMeat = json["hasMeat"] as? Bool ?? false
            let isVegan = json["isVegan"] as? Bool ?? false
            let isVegetarian = json["isVegetarian"] as? Bool ?? false
            let isSeasonal = json["isSeasonal"] as? Bool ?? false

            let seasonStr = json["season"] as? String
            let season = seasonStr != nil ? Dish.Season(rawValue: seasonStr!) : nil

            let difficultyStr = json["difficultyLevel"] as? String ?? "Medium"
            let difficultyLevel = Dish.DifficultyLevel(rawValue: difficultyStr) ?? .medium

            let preparationTime = json["preparationTime"] as? Int ?? 30
            let servings = json["servings"] as? Int ?? 4
            let instructions = json["instructions"] as? String ?? ""
            let tags = json["tags"] as? [String] ?? []

            let dish = Dish(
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
                tags: tags
            )

            dishes.append(dish)
        }

        return dishes
    }

    enum AIError: Error, LocalizedError {
        case missingAPIKey
        case invalidResponse
        case parsingFailed

        var errorDescription: String? {
            switch self {
            case .missingAPIKey:
                return "OpenAI API key not configured. Please add your API key in Settings."
            case .invalidResponse:
                return "Invalid response from AI service"
            case .parsingFailed:
                return "Failed to parse AI response"
            }
        }
    }
}
