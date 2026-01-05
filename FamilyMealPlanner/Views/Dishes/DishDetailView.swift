//
//  DishDetailView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct DishDetailView: View {
    let dish: Dish

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(dish.name)
                        .font(.title)
                        .fontWeight(.bold)

                    if !dish.description.isEmpty {
                        Text(dish.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 16) {
                        Label(dish.category.rawValue, systemImage: "tag.fill")
                        Label("\(dish.preparationTime) min", systemImage: "clock.fill")
                        Label("\(dish.servings) servings", systemImage: "person.2.fill")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(12)

                // Dietary badges
                HStack(spacing: 12) {
                    if dish.isVegan {
                        DietaryBadge(text: "Vegan", color: .green)
                    } else if dish.isVegetarian {
                        DietaryBadge(text: "Vegetarian", color: .green)
                    }

                    if dish.hasMeat {
                        DietaryBadge(text: "Contains Meat", color: .red)
                    }

                    if dish.isSeasonal, let season = dish.season {
                        DietaryBadge(text: season.rawValue, color: .orange)
                    }

                    DietaryBadge(text: dish.difficultyLevel.rawValue, color: .blue)
                }

                Divider()

                // Ingredients
                VStack(alignment: .leading, spacing: 12) {
                    Text("Ingredients")
                        .font(.title2)
                        .fontWeight(.bold)

                    ForEach(dish.ingredients, id: \.self) { ingredient in
                        HStack {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundColor(.orange)

                            Text(ingredient)
                        }
                    }
                }

                if !dish.instructions.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instructions")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(dish.instructions)
                            .font(.body)
                    }
                }

                if !dish.tags.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tags")
                            .font(.headline)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(dish.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(.systemGray5))
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DietaryBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color)
            .cornerRadius(8)
    }
}
