//
//  ContentView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var familyManager: FamilyManager
    @EnvironmentObject var preferencesManager: PreferencesManager
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        if hasCompletedOnboarding {
            MainTabView()
        } else {
            OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            MenuView()
                .tabItem {
                    Label("Menu", systemImage: "calendar")
                }

            DishesView()
                .tabItem {
                    Label("Dishes", systemImage: "fork.knife")
                }

            FamilyView()
                .tabItem {
                    Label("Family", systemImage: "person.3.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
