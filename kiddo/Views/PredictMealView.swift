//
//  PredictMealView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/23/26.
//

import CoreML
import SwiftUI

struct PredictMealView: View {
    @State private var records: [AttendanceRecord] = []
    @State private var selectedDate = Date()

    @State private var caloriesTarget: Double = 600
    @State private var selectedSeason = "Winter"
    @State private var selectedStock = "Medium"
    @State private var proteinG: Double = 22
    @State private var sugarG: Double = 4
    @State private var saltG: Double = 1
    @State private var vegetablesPortion = true
    @State private var wholegrain = true

    @State private var predictedMeal: String?
    @State private var predictedConfidence: Double?
    @State private var showPredictError = false
    @State private var predictErrorMessage = ""

    private let seasonOptions = ["Spring", "Summer", "Autumn", "Winter"]
    private let stockOptions = ["Low", "Medium", "High"]

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    datePickerCard
                    attendanceCountsCard
                    inputsCard
                    predictButton
                    resultCard
                }
                .padding(20)
            }
        }
        .navigationTitle("Predict Meal")
        .onAppear {
            records = AttendanceStorage.load()
        }
        .alert("Prediction failed", isPresented: $showPredictError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(predictErrorMessage)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Predict Meal")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Use attendance and nutrition inputs to predict a meal.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
    }

    private var datePickerCard: some View {
        card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Attendance date")
                    .font(.custom("Avenir Next", size: 14).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .labelsHidden()
            }
        }
    }

    private var attendanceCountsCard: some View {
        let counts = countsForSelectedDate()
        return card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Attendance counts")
                    .font(.custom("Avenir Next", size: 14).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    countRow(title: "Students", value: counts.students)
                    countRow(title: "Vegetarian", value: counts.vegetarian)
                    countRow(title: "Nut allergy", value: counts.nut)
                    countRow(title: "Dairy allergy", value: counts.dairy)
                    countRow(title: "Egg allergy", value: counts.egg)
                    countRow(title: "Gluten allergy", value: counts.gluten)
                    countRow(title: "Seafood allergy", value: counts.seafood)
                    countRow(title: "Non allergy", value: counts.nonAllergy)
                }
            }
        }
    }

    private func countRow(title: String, value: Int) -> some View {
        HStack {
            Text(title)
                .font(.custom("Avenir Next", size: 12))
                .foregroundColor(Color(NSColor.labelColor))
            Spacer()
            Text("\(value)")
                .font(.custom("Avenir Next", size: 12).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(NSColor.controlBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                )
        )
    }

    private var inputsCard: some View {
        card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Model inputs")
                    .font(.custom("Avenir Next", size: 14).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))

                Picker("Season", selection: $selectedSeason) {
                    ForEach(seasonOptions, id: \.self) { season in
                        Text(season).tag(season)
                    }
                }
                .pickerStyle(.menu)

                Picker("Available stock", selection: $selectedStock) {
                    ForEach(stockOptions, id: \.self) { stock in
                        Text(stock).tag(stock)
                    }
                }
                .pickerStyle(.menu)

                numericField(title: "Calories target", value: $caloriesTarget)
                numericField(title: "Protein (g)", value: $proteinG)
                numericField(title: "Sugar (g)", value: $sugarG)
                numericField(title: "Salt (g)", value: $saltG)

                Toggle("Vegetables portion", isOn: $vegetablesPortion)
                Toggle("Wholegrain", isOn: $wholegrain)
            }
        }
    }

    private func numericField(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Avenir Next", size: 12).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            TextField(title, value: value, format: .number)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var predictButton: some View {
        Button {
            predictMeal()
        } label: {
            Text("Predict Meal")
                .font(.custom("Avenir Next", size: 16).weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.accentColor)
                )
        }
        .buttonStyle(.plain)
    }

    private var resultCard: some View {
        card {
            VStack(alignment: .leading, spacing: 6) {
                Text("Prediction")
                    .font(.custom("Avenir Next", size: 14).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))

                if let meal = predictedMeal {
                    Text(meal)
                        .font(.custom("Avenir Next", size: 18).weight(.bold))
                        .foregroundColor(Color(NSColor.labelColor))

                    if let confidence = predictedConfidence {
                        Text("Confidence: \(confidenceString(confidence))")
                            .font(.custom("Avenir Next", size: 12))
                            .foregroundColor(Color(NSColor.labelColor))
                    }
                } else {
                    Text("Run a prediction to see the result.")
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundColor(Color(NSColor.labelColor))
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(NSColor.controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                    )
            )
    }

    private func predictMeal() {
        let counts = countsForSelectedDate()
        guard counts.students > 0 else {
            predictErrorMessage = "No attendance records found for the selected date."
            showPredictError = true
            return
        }

        guard let modelURL = Bundle.main.url(forResource: "FoodPredictorEngine", withExtension: "mlmodelc") else {
            predictErrorMessage = "Could not load the FoodPredictorEngine model."
            showPredictError = true
            return
        }

        do {
            let model = try MLModel(contentsOf: modelURL)
            let input: [String: MLFeatureValue] = [
                "students_count": MLFeatureValue(double: Double(counts.students)),
                "nut_allergy_count": MLFeatureValue(double: Double(counts.nut)),
                "dairy_allergy_count": MLFeatureValue(double: Double(counts.dairy)),
                "egg_allergy_count": MLFeatureValue(double: Double(counts.egg)),
                "gluten_allergy_count": MLFeatureValue(double: Double(counts.gluten)),
                "seafood_allergy_count": MLFeatureValue(double: Double(counts.seafood)),
                "non_allergy_count": MLFeatureValue(double: Double(counts.nonAllergy)),
                "vegetarian_count": MLFeatureValue(double: Double(counts.vegetarian)),
                "calories_target": MLFeatureValue(double: caloriesTarget),
                "season": MLFeatureValue(string: selectedSeason),
                "available_stock": MLFeatureValue(string: selectedStock),
                "protein_g": MLFeatureValue(double: proteinG),
                "sugar_g": MLFeatureValue(double: sugarG),
                "salt_g": MLFeatureValue(double: saltG),
                "vegetables_portion": MLFeatureValue(string: vegetablesPortion ? "Yes" : "No"),
                "wholegrain": MLFeatureValue(string: wholegrain ? "Yes" : "No")
            ]

            let provider = try MLDictionaryFeatureProvider(dictionary: input)
            let output = try model.prediction(from: provider)

            let predictedLabel = output.featureValue(for: "selected_meal")?.stringValue
                ?? output.featureValue(for: "classLabel")?.stringValue

            predictedMeal = predictedLabel

            if let label = predictedLabel {
                if let probs = output.featureValue(for: "selected_mealProbability")?.dictionaryValue {
                    predictedConfidence = probs[label]?.doubleValue
                } else if let probs = output.featureValue(for: "classLabelProbs")?.dictionaryValue {
                    predictedConfidence = probs[label]?.doubleValue
                } else {
                    predictedConfidence = nil
                }
            } else {
                predictedConfidence = nil
            }
        } catch {
            predictErrorMessage = "Prediction failed: \(error.localizedDescription)"
            showPredictError = true
        }
    }

    private func confidenceString(_ value: Double) -> String {
        let percent = value * 100
        return String(format: "%.1f%%", percent)
    }

    private func countsForSelectedDate() -> AttendanceCounts {
        let key = dateKey(from: selectedDate)
        let dayRecords = records.filter { $0.attendanceDate == key }

        var nut = 0
        var dairy = 0
        var egg = 0
        var gluten = 0
        var seafood = 0

        for record in dayRecords {
            let allergy = record.kidAllergy.lowercased()
            if allergy.contains("nut") {
                nut += 1
            } else if allergy.contains("dairy") {
                dairy += 1
            } else if allergy.contains("egg") {
                egg += 1
            } else if allergy.contains("gluten") {
                gluten += 1
            } else if allergy.contains("seafood") {
                seafood += 1
            }
        }

        let vegetarian = dayRecords.filter { $0.isVegetarian }.count
        let allergyTotal = nut + dairy + egg + gluten + seafood
        let nonAllergy = max(0, dayRecords.count - allergyTotal)

        return AttendanceCounts(
            students: dayRecords.count,
            nut: nut,
            dairy: dairy,
            egg: egg,
            gluten: gluten,
            seafood: seafood,
            nonAllergy: nonAllergy,
            vegetarian: vegetarian
        )
    }

    private func dateKey(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

private struct AttendanceCounts {
    let students: Int
    let nut: Int
    let dairy: Int
    let egg: Int
    let gluten: Int
    let seafood: Int
    let nonAllergy: Int
    let vegetarian: Int
}

#Preview {
    PredictMealView()
}
