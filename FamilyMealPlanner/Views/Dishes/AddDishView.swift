//
//  AddDishView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct AddDishView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var menuManager: MenuManager
    @EnvironmentObject var familyManager: FamilyManager
    @EnvironmentObject var preferencesManager: PreferencesManager

    @StateObject private var dictationService = DictationService()

    @State private var name = ""
    @State private var description = ""
    @State private var category = FamilyMember.FoodCategory.italian
    @State private var ingredients: [String] = []
    @State private var newIngredient = ""
    @State private var hasMeat = false
    @State private var isVegan = false
    @State private var isVegetarian = false
    @State private var isSeasonal = false
    @State private var season: Dish.Season = .allSeasons
    @State private var difficultyLevel = Dish.DifficultyLevel.medium
    @State private var preparationTime = 30
    @State private var servings = 4
    @State private var instructions = ""

    @State private var showingAITransform = false
    @State private var aiPrompt = ""
    @State private var isTransforming = false

    var body: some View {
        NavigationView {
            Form {
                Section("Quick Add with AI") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Describe a dish you'd like to make")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if dictationService.isRecording {
                            HStack {
                                Text(dictationService.recognizedText.isEmpty ? "Listening..." : dictationService.recognizedText)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        } else {
                            TextField("e.g., 'Pasta with tomato sauce'", text: $aiPrompt)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            if dictationService.authorizationStatus == .authorized {
                                Button(action: toggleDictation) {
                                    Label(
                                        dictationService.isRecording ? "Stop" : "Dictate",
                                        systemImage: dictationService.isRecording ? "stop.circle.fill" : "mic.circle.fill"
                                    )
                                    .foregroundColor(dictationService.isRecording ? .red : .blue)
                                }
                            } else if dictationService.authorizationStatus == .notDetermined {
                                Button("Enable Dictation") {
                                    dictationService.requestAuthorization()
                                }
                            }

                            Spacer()

                            Button(action: transformWithAI) {
                                if isTransforming {
                                    ProgressView()
                                } else {
                                    Label("Transform with AI", systemImage: "sparkles")
                                }
                            }
                            .disabled(aiPrompt.isEmpty && dictationService.recognizedText.isEmpty || isTransforming)
                        }
                    }
                }

                Section("Basic Info") {
                    TextField("Dish Name", text: $name)
                    TextField("Description", text: $description)

                    Picker("Category", selection: $category) {
                        ForEach(FamilyMember.FoodCategory.allCases, id: \.self) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }

                Section("Ingredients") {
                    ForEach(ingredients, id: \.self) { ingredient in
                        Text(ingredient)
                    }
                    .onDelete { indexSet in
                        ingredients.remove(atOffsets: indexSet)
                    }

                    HStack {
                        TextField("Add ingredient", text: $newIngredient)
                        Button("Add") {
                            if !newIngredient.isEmpty {
                                ingredients.append(newIngredient)
                                newIngredient = ""
                            }
                        }
                    }
                }

                Section("Dietary Info") {
                    Toggle("Contains Meat", isOn: $hasMeat)
                    Toggle("Vegan", isOn: $isVegan)
                        .onChange(of: isVegan) { newValue in
                            if newValue {
                                isVegetarian = false
                                hasMeat = false
                            }
                        }
                    Toggle("Vegetarian", isOn: $isVegetarian)
                        .onChange(of: isVegetarian) { newValue in
                            if newValue {
                                hasMeat = false
                            }
                        }
                }

                Section("Seasonal") {
                    Toggle("Seasonal Dish", isOn: $isSeasonal)

                    if isSeasonal {
                        Picker("Season", selection: $season) {
                            ForEach(Dish.Season.allCases, id: \.self) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                    }
                }

                Section("Cooking Details") {
                    Picker("Difficulty", selection: $difficultyLevel) {
                        ForEach(Dish.DifficultyLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }

                    Stepper("Preparation Time: \(preparationTime) min", value: $preparationTime, in: 5...240, step: 5)

                    Stepper("Servings: \(servings)", value: $servings, in: 1...12)
                }

                Section("Instructions") {
                    TextEditor(text: $instructions)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Add Dish")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveDish()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func toggleDictation() {
        if dictationService.isRecording {
            dictationService.stopRecording()
            aiPrompt = dictationService.recognizedText
        } else {
            dictationService.startRecording()
        }
    }

    private func transformWithAI() {
        isTransforming = true
        let prompt = aiPrompt.isEmpty ? dictationService.recognizedText : aiPrompt

        Task {
            do {
                let transformedDish = try await AIService.shared.transformDish(
                    desiredDish: prompt,
                    familyPreferences: preferencesManager.preferences,
                    familyMembers: familyManager.familyMembers
                )

                await MainActor.run {
                    name = transformedDish.name
                    description = transformedDish.description
                    category = transformedDish.category
                    ingredients = transformedDish.ingredients
                    hasMeat = transformedDish.hasMeat
                    isVegan = transformedDish.isVegan
                    isVegetarian = transformedDish.isVegetarian
                    isSeasonal = transformedDish.isSeasonal
                    season = transformedDish.season ?? .allSeasons
                    difficultyLevel = transformedDish.difficultyLevel
                    preparationTime = transformedDish.preparationTime
                    servings = transformedDish.servings
                    instructions = transformedDish.instructions
                    isTransforming = false
                }
            } catch {
                await MainActor.run {
                    isTransforming = false
                }
            }
        }
    }

    private func saveDish() {
        let dish = Dish(
            name: name,
            description: description,
            category: category,
            ingredients: ingredients,
            hasMeat: hasMeat,
            isVegan: isVegan,
            isVegetarian: isVegetarian,
            isSeasonal: isSeasonal,
            season: isSeasonal ? season : nil,
            difficultyLevel: difficultyLevel,
            preparationTime: preparationTime,
            servings: servings,
            instructions: instructions
        )

        Task {
            await menuManager.addDish(dish)
            dismiss()
        }
    }
}
