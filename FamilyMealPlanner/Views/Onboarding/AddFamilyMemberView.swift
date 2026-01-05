//
//  AddFamilyMemberView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct AddFamilyMemberView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var familyManager: FamilyManager

    @State private var name = ""
    @State private var avatarEmoji = "👤"
    @State private var selectedSkillLevel = FamilyMember.CookingSkillLevel.beginner
    @State private var selectedRestrictions: Set<FamilyMember.DietaryRestriction> = [.none]
    @State private var selectedCategories: Set<FamilyMember.FoodCategory> = []
    @State private var tastes: [String] = []
    @State private var dislikes: [String] = []
    @State private var newTaste = ""
    @State private var newDislike = ""

    let emojiOptions = ["👤", "👨", "👩", "👦", "👧", "👶", "🧑", "👴", "👵"]

    var body: some View {
        NavigationView {
            Form {
                Section("Basic Info") {
                    TextField("Name", text: $name)

                    Picker("Avatar", selection: $avatarEmoji) {
                        ForEach(emojiOptions, id: \.self) { emoji in
                            Text(emoji).tag(emoji)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Cooking Skills", selection: $selectedSkillLevel) {
                        ForEach(FamilyMember.CookingSkillLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                }

                Section("Dietary Restrictions") {
                    ForEach(FamilyMember.DietaryRestriction.allCases, id: \.self) { restriction in
                        Toggle(restriction.rawValue, isOn: Binding(
                            get: { selectedRestrictions.contains(restriction) },
                            set: { isSelected in
                                if isSelected {
                                    if restriction == .none {
                                        selectedRestrictions = [.none]
                                    } else {
                                        selectedRestrictions.remove(.none)
                                        selectedRestrictions.insert(restriction)
                                    }
                                } else {
                                    selectedRestrictions.remove(restriction)
                                    if selectedRestrictions.isEmpty {
                                        selectedRestrictions = [.none]
                                    }
                                }
                            }
                        ))
                    }
                }

                Section("Favorite Food Categories") {
                    ForEach(FamilyMember.FoodCategory.allCases, id: \.self) { category in
                        Toggle(category.rawValue, isOn: Binding(
                            get: { selectedCategories.contains(category) },
                            set: { isSelected in
                                if isSelected {
                                    selectedCategories.insert(category)
                                } else {
                                    selectedCategories.remove(category)
                                }
                            }
                        ))
                    }
                }

                Section("Likes") {
                    ForEach(tastes, id: \.self) { taste in
                        Text(taste)
                    }
                    .onDelete { indexSet in
                        tastes.remove(atOffsets: indexSet)
                    }

                    HStack {
                        TextField("Add something they like", text: $newTaste)
                        Button("Add") {
                            if !newTaste.isEmpty {
                                tastes.append(newTaste)
                                newTaste = ""
                            }
                        }
                    }
                }

                Section("Dislikes") {
                    ForEach(dislikes, id: \.self) { dislike in
                        Text(dislike)
                    }
                    .onDelete { indexSet in
                        dislikes.remove(atOffsets: indexSet)
                    }

                    HStack {
                        TextField("Add something they dislike", text: $newDislike)
                        Button("Add") {
                            if !newDislike.isEmpty {
                                dislikes.append(newDislike)
                                newDislike = ""
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Family Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMember()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveMember() {
        let member = FamilyMember(
            name: name,
            tastes: tastes,
            dislikes: dislikes,
            cookingSkills: selectedSkillLevel,
            dietaryRestrictions: Array(selectedRestrictions),
            favoriteCategories: Array(selectedCategories),
            avatarEmoji: avatarEmoji
        )

        Task {
            await familyManager.addFamilyMember(member)
            dismiss()
        }
    }
}
