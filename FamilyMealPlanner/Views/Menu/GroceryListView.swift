//
//  GroceryListView.swift
//  FamilyMealPlanner
//

import SwiftUI

struct GroceryListView: View {
    @Environment(\.dismiss) var dismiss
    @State var groceryList: [GroceryItem]

    var body: some View {
        NavigationView {
            List {
                Section {
                    ForEach($groceryList) { $item in
                        HStack {
                            Button(action: {
                                item.isChecked.toggle()
                            }) {
                                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(item.isChecked ? .green : .gray)
                            }

                            Text(item.name)
                                .strikethrough(item.isChecked)
                                .foregroundColor(item.isChecked ? .secondary : .primary)

                            Spacer()

                            if item.quantity > 1 {
                                Text("×\(item.quantity)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color(.systemGray5))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }

                Section {
                    HStack {
                        Text("Total Items")
                            .fontWeight(.semibold)
                        Spacer()
                        Text("\(groceryList.count)")
                    }

                    HStack {
                        Text("Checked")
                            .fontWeight(.semibold)
                        Spacer()
                        Text("\(groceryList.filter { $0.isChecked }.count)")
                            .foregroundColor(.green)
                    }

                    HStack {
                        Text("Remaining")
                            .fontWeight(.semibold)
                        Spacer()
                        Text("\(groceryList.filter { !$0.isChecked }.count)")
                            .foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("Grocery List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(
                        item: generateGroceryListText(),
                        preview: SharePreview("Grocery List")
                    ) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private func generateGroceryListText() -> String {
        var text = "Grocery List\n\n"
        for item in groceryList.sorted(by: { $0.name < $1.name }) {
            text += "• \(item.name)"
            if item.quantity > 1 {
                text += " (×\(item.quantity))"
            }
            text += "\n"
        }
        return text
    }
}
