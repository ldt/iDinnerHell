//
//  FamilyView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct FamilyView: View {
    @EnvironmentObject var familyManager: FamilyManager
    @State private var showingAddMember = false

    var body: some View {
        NavigationView {
            List {
                if familyManager.familyMembers.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No Family Members")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Add family members to personalize your meal plans")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(familyManager.familyMembers) { member in
                        NavigationLink(destination: FamilyMemberDetailView(member: member)) {
                            FamilyMemberListRow(member: member)
                        }
                    }
                    .onDelete(perform: deleteMember)
                }
            }
            .navigationTitle("Family")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddMember = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddMember) {
                AddFamilyMemberView()
            }
        }
    }

    private func deleteMember(at offsets: IndexSet) {
        for index in offsets {
            let member = familyManager.familyMembers[index]
            Task {
                await familyManager.deleteFamilyMember(member)
            }
        }
    }
}

struct FamilyMemberListRow: View {
    let member: FamilyMember

    var body: some View {
        HStack(spacing: 16) {
            Text(member.avatarEmoji)
                .font(.system(size: 40))

            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.headline)

                Text(member.cookingSkills.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !member.dietaryRestrictions.isEmpty && member.dietaryRestrictions != [.none] {
                    HStack {
                        ForEach(member.dietaryRestrictions.prefix(2), id: \.self) { restriction in
                            Text(restriction.rawValue)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .cornerRadius(4)
                        }
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct FamilyMemberDetailView: View {
    let member: FamilyMember

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        Text(member.avatarEmoji)
                            .font(.system(size: 80))

                        Text(member.name)
                            .font(.title)
                            .fontWeight(.bold)

                        Text(member.cookingSkills.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }

            if !member.dietaryRestrictions.isEmpty && member.dietaryRestrictions != [.none] {
                Section("Dietary Restrictions") {
                    ForEach(member.dietaryRestrictions, id: \.self) { restriction in
                        Text(restriction.rawValue)
                    }
                }
            }

            if !member.favoriteCategories.isEmpty {
                Section("Favorite Categories") {
                    ForEach(member.favoriteCategories, id: \.self) { category in
                        Text(category.rawValue)
                    }
                }
            }

            if !member.tastes.isEmpty {
                Section("Likes") {
                    ForEach(member.tastes, id: \.self) { taste in
                        HStack {
                            Image(systemName: "hand.thumbsup.fill")
                                .foregroundColor(.green)
                            Text(taste)
                        }
                    }
                }
            }

            if !member.dislikes.isEmpty {
                Section("Dislikes") {
                    ForEach(member.dislikes, id: \.self) { dislike in
                        HStack {
                            Image(systemName: "hand.thumbsdown.fill")
                                .foregroundColor(.red)
                            Text(dislike)
                        }
                    }
                }
            }
        }
        .navigationTitle(member.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
