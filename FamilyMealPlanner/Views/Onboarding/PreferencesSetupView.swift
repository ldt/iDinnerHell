//
//  PreferencesSetupView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct PreferencesSetupView: View {
    @EnvironmentObject var preferencesManager: PreferencesManager
    let onComplete: () -> Void

    @State private var isVegetarian = false
    @State private var isVegan = false
    @State private var maxMeatDishesPerWeek = 7.0
    @State private var preferSeasonal = true
    @State private var budgetLevel = FamilyPreferences.BudgetLevel.moderate
    @State private var cookingTime = FamilyPreferences.CookingTimePreference.moderate
    @State private var avoidIngredients: [String] = []
    @State private var newIngredient = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Family Diet")) {
                    Toggle("Vegetarian Family", isOn: $isVegetarian)
                        .onChange(of: isVegetarian) { newValue in
                            if newValue && isVegan {
                                isVegan = false
                            }
                        }

                    Toggle("Vegan Family", isOn: $isVegan)
                        .onChange(of: isVegan) { newValue in
                            if newValue {
                                isVegetarian = false
                            }
                        }
                }

                Section(header: Text("Meat Preferences"),
                        footer: Text("Maximum number of dishes with meat per week")) {
                    Stepper("\(Int(maxMeatDishesPerWeek)) dishes with meat per week",
                            value: $maxMeatDishesPerWeek,
                            in: 0...7,
                            step: 1)
                }

                Section("Cooking Preferences") {
                    Toggle("Prefer Seasonal Vegetables", isOn: $preferSeasonal)

                    Picker("Budget Level", selection: $budgetLevel) {
                        ForEach(FamilyPreferences.BudgetLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }

                    Picker("Cooking Time", selection: $cookingTime) {
                        ForEach(FamilyPreferences.CookingTimePreference.allCases, id: \.self) { time in
                            Text(time.rawValue).tag(time)
                        }
                    }
                }

                Section("Avoid Ingredients") {
                    ForEach(avoidIngredients, id: \.self) { ingredient in
                        Text(ingredient)
                    }
                    .onDelete { indexSet in
                        avoidIngredients.remove(atOffsets: indexSet)
                    }

                    HStack {
                        TextField("Add ingredient to avoid", text: $newIngredient)
                        Button("Add") {
                            if !newIngredient.isEmpty {
                                avoidIngredients.append(newIngredient)
                                newIngredient = ""
                            }
                        }
                    }
                }

                Section {
                    Button(action: savePreferences) {
                        Text("Complete Setup")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .cornerRadius(15)
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Family Preferences")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func savePreferences() {
        let preferences = FamilyPreferences(
            isVeganFamily: isVegan,
            isVegetarianFamily: isVegetarian,
            maxMeatDishesPerWeek: Int(maxMeatDishesPerWeek),
            preferSeasonalVegetables: preferSeasonal,
            budgetLevel: budgetLevel,
            preferredMealTypes: [.dinner],
            avoidIngredients: avoidIngredients,
            cookingTimePreference: cookingTime
        )

        Task {
            await preferencesManager.updatePreferences(preferences)
            onComplete()
        }
    }
}
