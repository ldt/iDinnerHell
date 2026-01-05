//
//  PreferencesManager.swift
//  FamilyMealPlanner
//

import Foundation
import SwiftUI

@MainActor
class PreferencesManager: ObservableObject {
    @Published var preferences: FamilyPreferences
    @Published var isLoading = false
    @Published var error: String?

    private let cloudKit = CloudKitManager.shared

    init() {
        preferences = FamilyPreferences()
        Task {
            await loadPreferences()
        }
    }

    func loadPreferences() async {
        isLoading = true
        defer { isLoading = false }

        do {
            if let loadedPreferences = try await cloudKit.fetchPreferences() {
                preferences = loadedPreferences
            }
        } catch {
            self.error = "Failed to load preferences: \(error.localizedDescription)"
        }
    }

    func savePreferences() async {
        do {
            try await cloudKit.savePreferences(preferences)
        } catch {
            self.error = "Failed to save preferences: \(error.localizedDescription)"
        }
    }

    func updatePreferences(_ newPreferences: FamilyPreferences) async {
        preferences = newPreferences
        await savePreferences()
    }
}
