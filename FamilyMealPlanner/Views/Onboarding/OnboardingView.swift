//
//  OnboardingView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentStep = 0

    var body: some View {
        NavigationView {
            ZStack {
                switch currentStep {
                case 0:
                    WelcomeView(onContinue: { currentStep += 1 })
                case 1:
                    FamilySetupView(onContinue: { currentStep += 1 })
                case 2:
                    PreferencesSetupView(onComplete: {
                        hasCompletedOnboarding = true
                    })
                default:
                    Text("Setup Complete!")
                }
            }
        }
    }
}

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            Image(systemName: "house.fill")
                .font(.system(size: 80))
                .foregroundColor(.orange)

            Text("Welcome to\nFamily Meal Planner")
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text("Plan delicious meals that everyone in your family will love")
                .font(.title3)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()

            Button(action: onContinue) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(15)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
}

struct FamilySetupView: View {
    @EnvironmentObject var familyManager: FamilyManager
    let onContinue: () -> Void

    @State private var showingAddMember = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Add Your Family Members")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top, 40)

            Text("Tell us about each person's tastes and cooking skills")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            if familyManager.familyMembers.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)

                    Text("No family members yet")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    Text("Add at least one family member to continue")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 60)
            } else {
                ScrollView {
                    ForEach(familyManager.familyMembers) { member in
                        FamilyMemberRow(member: member)
                            .padding(.horizontal)
                    }
                }
            }

            Spacer()

            Button(action: { showingAddMember = true }) {
                Label("Add Family Member", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(15)
            }
            .padding(.horizontal, 40)

            if !familyManager.familyMembers.isEmpty {
                Button(action: onContinue) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 40)
            }

            Spacer()
                .frame(height: 40)
        }
        .sheet(isPresented: $showingAddMember) {
            AddFamilyMemberView()
        }
    }
}

struct FamilyMemberRow: View {
    let member: FamilyMember

    var body: some View {
        HStack {
            Text(member.avatarEmoji)
                .font(.system(size: 40))

            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.headline)

                Text(member.cookingSkills.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !member.favoriteCategories.isEmpty {
                    Text("Likes: \(member.favoriteCategories.map { $0.rawValue }.prefix(2).joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
