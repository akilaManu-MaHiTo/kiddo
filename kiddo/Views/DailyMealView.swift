//
//  DailyMealView.swift
//  kiddo
//
//  Created by Supun Liyanage on 6/2/26.
//

import SwiftUI

struct DailyMealView: View {
    @State private var meals: [Meal] = []
    @State private var selectedDate = Date()

    private var selectedDayMeals: [Meal] {
        meals
            .filter { Calendar.current.isDate($0.mealDate, inSameDayAs: selectedDate) }
            .sorted { $0.mealName.localizedCaseInsensitiveCompare($1.mealName) == .orderedAscending }
    }

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    dateCard

                    if selectedDayMeals.isEmpty {
                        emptyState
                    } else {
                        ForEach(selectedDayMeals) { meal in
                            mealRow(meal)
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Daily Meal")
        .onAppear {
            meals = MealStorage.load()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Daily Meal")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Review meal details and mark each one as served.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
    }

    private var dateCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Select Date")
                .font(.custom("Avenir Next", size: 13).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No meals for this date")
                .font(.custom("Avenir Next", size: 18).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Create a meal for the selected day to see it here.")
                .font(.custom("Avenir Next", size: 13))
                .foregroundColor(Color(NSColor.labelColor))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func mealRow(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.mealName)
                        .font(.custom("Avenir Next", size: 16).weight(.semibold))
                        .foregroundColor(Color(NSColor.labelColor))
                    Text("Category: \(meal.category)")
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundColor(Color(NSColor.labelColor))
                    Text(formattedDate(from: meal.mealDate))
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundColor(Color(NSColor.labelColor))
                }

                Spacer()

                Text(meal.isServed ? "Served" : "Pending")
                    .font(.custom("Avenir Next", size: 11).weight(.semibold))
                    .foregroundColor(meal.isServed ? .green : .orange)
            }

            Toggle("Mark as served", isOn: binding(for: meal))
                .toggleStyle(.switch)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func binding(for meal: Meal) -> Binding<Bool> {
        Binding(
            get: {
                meals.first(where: { $0.id == meal.id })?.isServed ?? false
            },
            set: { newValue in
                guard let index = meals.firstIndex(where: { $0.id == meal.id }) else { return }
                meals[index].isServed = newValue
                MealStorage.save(meals)
            }
        )
    }

    private func formattedDate(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMM yyyy"
        return formatter.string(from: date)
    }
}

#Preview {
    DailyMealView()
}