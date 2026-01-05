//
//  FamilyMealPlannerApp.swift
//  FamilyMealPlanner
//
//  A comprehensive iOS app for family meal planning with CloudKit sync
//

import SwiftUI
import CloudKit

@main
struct FamilyMealPlannerApp: App {
    @StateObject private var cloudKitManager = CloudKitManager.shared
    @StateObject private var familyManager = FamilyManager()
    @StateObject private var menuManager = MenuManager()
    @StateObject private var preferencesManager = PreferencesManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cloudKitManager)
                .environmentObject(familyManager)
                .environmentObject(menuManager)
                .environmentObject(preferencesManager)
                .onAppear {
                    cloudKitManager.requestPermission()
                    cloudKitManager.checkAccountStatus()
                }
        }
    }
}
