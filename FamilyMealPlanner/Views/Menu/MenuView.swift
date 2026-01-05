//
//  MenuView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct MenuView: View {
    @EnvironmentObject var menuManager: MenuManager
    @EnvironmentObject var familyManager: FamilyManager
    @EnvironmentObject var preferencesManager: PreferencesManager

    @State private var showingGroceryList = false

    var body: some View {
        NavigationView {
            ZStack {
                if let menu = menuManager.currentMenu {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Week header
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("This Week's Menu")
                                        .font(.title2)
                                        .fontWeight(.bold)

                                    Text(weekDateRange(from: menu.weekStartDate))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Button(action: { showingGroceryList = true }) {
                                    Label("Grocery List", systemImage: "cart.fill")
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.green)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)

                            // Daily meals
                            ForEach(menu.meals) { meal in
                                DayMealCard(
                                    meal: meal,
                                    assignedCookName: familyManager.getMember(by: meal.assignedCook ?? "")?.name
                                )
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No Menu Generated Yet")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Generate a weekly menu based on your family's preferences")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Button(action: generateMenu) {
                            if menuManager.isGenerating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Generate Menu")
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 200)
                        .padding()
                        .background(menuManager.isGenerating ? Color.gray : Color.orange)
                        .cornerRadius(15)
                        .disabled(menuManager.isGenerating)
                    }
                    .padding()
                }
            }
            .navigationTitle("Weekly Menu")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: generateMenu) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                    .disabled(menuManager.isGenerating)
                }
            }
            .sheet(isPresented: $showingGroceryList) {
                if let menu = menuManager.currentMenu {
                    GroceryListView(groceryList: menu.groceryList)
                }
            }
        }
    }

    private func generateMenu() {
        Task {
            await menuManager.generateWeeklyMenu(
                familyMembers: familyManager.familyMembers,
                preferences: preferencesManager.preferences
            )
        }
    }

    private func weekDateRange(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        let endDate = Calendar.current.date(byAdding: .day, value: 6, to: date) ?? date

        return "\(formatter.string(from: date)) - \(formatter.string(from: endDate))"
    }
}

struct DayMealCard: View {
    let meal: DayMeal
    let assignedCookName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(meal.day.rawValue)
                    .font(.headline)
                    .foregroundColor(.orange)

                Spacer()

                if let cookName = assignedCookName {
                    Label(cookName, systemImage: "person.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Text(meal.dish.name)
                .font(.title3)
                .fontWeight(.semibold)

            if !meal.dish.description.isEmpty {
                Text(meal.dish.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack(spacing: 12) {
                Label("\(meal.dish.preparationTime) min", systemImage: "clock")
                    .font(.caption)

                Label(meal.dish.category.rawValue, systemImage: "tag")
                    .font(.caption)

                if meal.dish.hasMeat {
                    Image(systemName: "fish.fill")
                        .font(.caption)
                } else if meal.dish.isVegan {
                    Image(systemName: "leaf.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }

                Spacer()
            }
            .foregroundColor(.secondary)

            // Member compatibility
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(meal.memberCompatibility) { compat in
                        MemberCompatibilityBadge(compatibility: compat)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct MemberCompatibilityBadge: View {
    let compatibility: MemberCompatibility

    var body: some View {
        HStack(spacing: 4) {
            Text(compatibility.memberName)
                .font(.caption2)

            Image(systemName: compatibility.willLike ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.caption2)
                .foregroundColor(compatibility.willLike ? .green : .orange)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}
