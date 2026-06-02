//
//  CreateMealView.swift
//  kiddo
//
//  Created by Supun Liyanage on 6/2/26.
//

import SwiftUI

struct CreateMealView: View {
    @State private var mealName = ""
    @State private var selectedCategory = "Breakfast"
    @State private var selectedDate = Date()
    @State private var showValidationAlert = false
    @State private var showSuccessAlert = false

    private let categories = ["Breakfast", "Lunch", "Dinner", "Snack"]

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    formCard
                    saveButton
                }
                .padding(20)
            }
        }
        .navigationTitle("Create Meal")
        .alert("Check the details", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Meal name cannot be empty.")
        }
        .alert("Saved", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Meal saved locally.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Create Meal")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Save a meal with its category and date.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            labeledField("Meal Name", text: $mealName)

            VStack(alignment: .leading, spacing: 6) {
                Text("Category")
                    .font(.custom("Avenir Next", size: 12).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))
                Picker("Category", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.menu)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(NSColor.controlBackgroundColor))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )
                )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Date")
                    .font(.custom("Avenir Next", size: 12).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(NSColor.controlBackgroundColor))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
                            )
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private var saveButton: some View {
        Button {
            guard !mealNameTrimmed.isEmpty else {
                showValidationAlert = true
                return
            }

            let meal = Meal(
                mealName: mealNameTrimmed,
                category: selectedCategory,
                mealDate: selectedDate,
                isServed: false
            )

            var meals = MealStorage.load()
            meals.append(meal)
            MealStorage.save(meals)

            mealName = ""
            selectedCategory = categories.first ?? "Breakfast"
            selectedDate = Date()
            showSuccessAlert = true
        } label: {
            HStack {
                Text("Save Meal")
                    .font(.custom("Avenir Next", size: 16).weight(.semibold))
                Spacer()
                Image(systemName: "tray.and.arrow.down")
            }
            .foregroundColor(.white)
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 0.21, green: 0.48, blue: 0.75))
                    .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)
            )
        }
        .buttonStyle(.plain)
    }

    private func labeledField(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Avenir Next", size: 12).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            TextField(title, text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var mealNameTrimmed: String {
        mealName.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    CreateMealView()
}