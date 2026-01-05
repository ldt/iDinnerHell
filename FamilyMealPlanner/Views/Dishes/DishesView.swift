//
//  DishesView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct DishesView: View {
    @EnvironmentObject var menuManager: MenuManager
    @State private var showingAddDish = false
    @State private var searchText = ""
    @State private var selectedCategory: FamilyMember.FoodCategory?

    var filteredDishes: [Dish] {
        var dishes = menuManager.dishes

        if !searchText.isEmpty {
            dishes = dishes.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let category = selectedCategory {
            dishes = dishes.filter { $0.category == category }
        }

        return dishes
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryFilterButton(
                            title: "All",
                            isSelected: selectedCategory == nil,
                            action: { selectedCategory = nil }
                        )

                        ForEach(FamilyMember.FoodCategory.allCases, id: \.self) { category in
                            CategoryFilterButton(
                                title: category.rawValue,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(Color(.systemBackground))

                if filteredDishes.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "fork.knife.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No Dishes Yet")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("Add dishes to start building your weekly menus")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(filteredDishes) { dish in
                            NavigationLink(destination: DishDetailView(dish: dish)) {
                                DishRow(dish: dish)
                            }
                        }
                        .onDelete(perform: deleteDishes)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Dishes")
            .searchable(text: $searchText, prompt: "Search dishes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddDish = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddDish) {
                AddDishView()
            }
        }
    }

    private func deleteDishes(at offsets: IndexSet) {
        for index in offsets {
            let dish = filteredDishes[index]
            Task {
                await menuManager.deleteDish(dish)
            }
        }
    }
}

struct DishRow: View {
    let dish: Dish

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(dish.name)
                    .font(.headline)

                Text(dish.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    Label("\(dish.preparationTime) min", systemImage: "clock")
                        .font(.caption2)

                    if dish.hasMeat {
                        Image(systemName: "fish.fill")
                            .font(.caption2)
                    } else if dish.isVegan {
                        Label("Vegan", systemImage: "leaf.fill")
                            .font(.caption2)
                            .foregroundColor(.green)
                    } else if dish.isVegetarian {
                        Label("Vegetarian", systemImage: "leaf")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                }
                .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.orange : Color(.systemGray5))
                .cornerRadius(20)
        }
    }
}
