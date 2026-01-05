//
//  SettingsView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var preferencesManager: PreferencesManager
    @EnvironmentObject var cloudKitManager: CloudKitManager
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var showingAPIKeyAlert = false
    @State private var apiKey = ""

    var body: some View {
        NavigationView {
            Form {
                Section("iCloud Sync") {
                    HStack {
                        Text("iCloud Status")
                        Spacer()
                        if cloudKitManager.isSignedInToiCloud {
                            Label("Connected", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Label("Not Connected", systemImage: "xmark.circle.fill")
                                .foregroundColor(.red)
                        }
                    }

                    Button("Sync Now") {
                        Task {
                            await cloudKitManager.syncAll()
                        }
                    }
                    .disabled(cloudKitManager.isSyncing)
                }

                Section("AI Settings") {
                    Button("Configure OpenAI API Key") {
                        apiKey = UserDefaults.standard.string(forKey: "OpenAIAPIKey") ?? ""
                        showingAPIKeyAlert = true
                    }

                    Text("API key is required for AI-powered dish transformation and suggestions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("Family Preferences") {
                    NavigationLink("Edit Preferences") {
                        EditPreferencesView()
                    }
                }

                Section("App") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Button("Reset Onboarding") {
                        hasCompletedOnboarding = false
                    }
                    .foregroundColor(.orange)
                }

                Section {
                    Link(destination: URL(string: "https://github.com/yourusername/family-meal-planner")!) {
                        HStack {
                            Text("GitHub Repository")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("OpenAI API Key", isPresented: $showingAPIKeyAlert) {
                TextField("API Key", text: $apiKey)
                Button("Cancel", role: .cancel) { }
                Button("Save") {
                    AIService.shared.setAPIKey(apiKey)
                }
            } message: {
                Text("Enter your OpenAI API key to enable AI features")
            }
        }
    }
}

struct EditPreferencesView: View {
    @EnvironmentObject var preferencesManager: PreferencesManager

    @State private var isVegetarian: Bool
    @State private var isVegan: Bool
    @State private var maxMeatDishesPerWeek: Int
    @State private var preferSeasonal: Bool
    @State private var budgetLevel: FamilyPreferences.BudgetLevel
    @State private var cookingTime: FamilyPreferences.CookingTimePreference
    @State private var avoidIngredients: [String]
    @State private var newIngredient = ""

    init() {
        let prefs = PreferencesManager().preferences
        _isVegetarian = State(initialValue: prefs.isVegetarianFamily)
        _isVegan = State(initialValue: prefs.isVeganFamily)
        _maxMeatDishesPerWeek = State(initialValue: prefs.maxMeatDishesPerWeek)
        _preferSeasonal = State(initialValue: prefs.preferSeasonalVegetables)
        _budgetLevel = State(initialValue: prefs.budgetLevel)
        _cookingTime = State(initialValue: prefs.cookingTimePreference)
        _avoidIngredients = State(initialValue: prefs.avoidIngredients)
    }

    var body: some View {
        Form {
            Section("Family Diet") {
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

            Section("Meat Preferences") {
                Stepper("\(maxMeatDishesPerWeek) dishes with meat per week",
                        value: $maxMeatDishesPerWeek,
                        in: 0...7)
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
        }
        .navigationTitle("Edit Preferences")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    savePreferences()
                }
            }
        }
        .onAppear {
            loadCurrentPreferences()
        }
    }

    private func loadCurrentPreferences() {
        let prefs = preferencesManager.preferences
        isVegetarian = prefs.isVegetarianFamily
        isVegan = prefs.isVeganFamily
        maxMeatDishesPerWeek = prefs.maxMeatDishesPerWeek
        preferSeasonal = prefs.preferSeasonalVegetables
        budgetLevel = prefs.budgetLevel
        cookingTime = prefs.cookingTimePreference
        avoidIngredients = prefs.avoidIngredients
    }

    private func savePreferences() {
        var updatedPrefs = preferencesManager.preferences
        updatedPrefs.isVegetarianFamily = isVegetarian
        updatedPrefs.isVeganFamily = isVegan
        updatedPrefs.maxMeatDishesPerWeek = maxMeatDishesPerWeek
        updatedPrefs.preferSeasonalVegetables = preferSeasonal
        updatedPrefs.budgetLevel = budgetLevel
        updatedPrefs.cookingTimePreference = cookingTime
        updatedPrefs.avoidIngredients = avoidIngredients

        Task {
            await preferencesManager.updatePreferences(updatedPrefs)
        }
    }
}
