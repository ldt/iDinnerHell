//
//  FamilyManager.swift
//  FamilyMealPlanner
//

import Foundation
import SwiftUI

@MainActor
class FamilyManager: ObservableObject {
    @Published var familyMembers: [FamilyMember] = []
    @Published var isLoading = false
    @Published var error: String?

    private let cloudKit = CloudKitManager.shared

    init() {
        Task {
            await loadFamilyMembers()
        }
    }

    func loadFamilyMembers() async {
        isLoading = true
        defer { isLoading = false }

        do {
            familyMembers = try await cloudKit.fetchFamilyMembers()
        } catch {
            self.error = "Failed to load family members: \(error.localizedDescription)"
        }
    }

    func addFamilyMember(_ member: FamilyMember) async {
        do {
            try await cloudKit.saveFamilyMember(member)
            familyMembers.append(member)
        } catch {
            self.error = "Failed to add family member: \(error.localizedDescription)"
        }
    }

    func updateFamilyMember(_ member: FamilyMember) async {
        do {
            try await cloudKit.saveFamilyMember(member)
            if let index = familyMembers.firstIndex(where: { $0.id == member.id }) {
                familyMembers[index] = member
            }
        } catch {
            self.error = "Failed to update family member: \(error.localizedDescription)"
        }
    }

    func deleteFamilyMember(_ member: FamilyMember) async {
        do {
            try await cloudKit.deleteFamilyMember(member)
            familyMembers.removeAll { $0.id == member.id }
        } catch {
            self.error = "Failed to delete family member: \(error.localizedDescription)"
        }
    }

    func getMember(by id: String) -> FamilyMember? {
        familyMembers.first { $0.id == id }
    }
}
