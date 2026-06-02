//
//  RegisterKidView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import SwiftUI

struct RegisterKidView: View {
    @State private var kidId = ""
    @State private var kidName = ""
    @State private var kidAge = "07"
    @State private var allergy = "Non Alergy"
    @State private var address = ""
    @State private var mobileNumber = ""
    @State private var isVegetarian = false
    @State private var showValidationAlert = false
    @State private var showSuccessAlert = false

    private let allergyOptions = [
        "Dairy Allergy",
        "Egg Allergy",
        "Nut Allergy",
        "Gluten alergy",
        "Seafood Alergy",
        "Non Alergy"
    ]

    private let ageOptions = [
        "07",
        "08",
        "09",
        "10",
        "11",
        "12",
        "13",
        "14",
        "15"
    ]

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    card(title: "General Details") {
                        
                        //Kid Id Input Field
                        labeledField("Kid ID", text: $kidId) { field in
                            #if os(iOS)
                            AnyView(noAutoCap(disableAutocorrect(field.keyboardType(.numberPad))))
                            #else
                            AnyView(noAutoCap(disableAutocorrect(field)))
                            #endif
                        }
                        .onChange(of: kidId) {
                            kidId = kidId.filter { $0.isNumber }
                        }
                        
                        //Kid Name Input Field
                        labeledField("Full Name", text: $kidName) { field in
                            AnyView(wordsAutoCap(field))
                        }
                        
                        //Kid Age Drop Down
                        labeledPicker("Age", selection: $kidAge, options: ageOptions)
                        
                        //Alergy Drop Down
                        labeledPicker("Meal Allergy", selection: $allergy, options: allergyOptions)
                        
                        //Toggle Selection If Kid is Vegetarian or Not
                        Toggle("Vegetarian", isOn: $isVegetarian)
                            .toggleStyle(.switch)
                    }

                    card(title: "Contacts") {
                        
                        //Address Input Field
                        labeledField("Parent's Address", text: $address) { field in
                            AnyView(field)
                        }
                        
                        //Mobile Number Input Field
                        labeledField("Parent's Mobile Number", text: $mobileNumber) { field in
                            #if os(iOS)
                            AnyView(noAutoCap(disableAutocorrect(field.keyboardType(.phonePad))))
                            #else
                            AnyView(noAutoCap(disableAutocorrect(field)))
                            #endif
                        }
                        .onChange(of: mobileNumber) {
                            let digitsOnly = mobileNumber.filter { $0.isNumber }
                            mobileNumber = String(digitsOnly.prefix(10))
                        }
                    }
                    Button {
                        guard isFormValid else {
                            showValidationAlert = true
                            return
                        }
                        let kid = Kid(
                            id: UUID(),
                            kidId: kidIdTrimmed,
                            kidName: kidNameTrimmed,
                            kidAge: kidAge,
                            allergy: allergy,
                            address: address.trimmedValue,
                            mobileNumber: mobileTrimmed,
                            isVegetarian: isVegetarian,
                            isActive: false
                        )
                        var storedKids = KidStorage.load()
                        storedKids.append(kid)
                        KidStorage.save(storedKids)
                        kidId = ""
                        kidName = ""
                        kidAge = "07"
                        allergy = allergyOptions.first ?? "Non Alergy"
                        address = ""
                        mobileNumber = ""
                        isVegetarian = false
                        showSuccessAlert = true
                    } label: {
                        actionButton
                    }
                    .disabled(!canAttemptSave)
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
        }
        .alert("Check the details", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(validationMessage)
        }
        .alert("Registered", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Kid registered successfully.")
        }
        .navigationTitle("Register Kid")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Register Kid")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Save a new profile with verified details.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
        .padding(.top, 8)
    }

    private func card<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.custom("Avenir Next", size: 15).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.controlBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func labeledField(
        _ title: String,
        text: Binding<String>,
        transform: (TextField<Text>) -> AnyView
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom("Avenir Next", size: 12).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            transform(TextField(title, text: text))
                .foregroundColor(.black)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )
                )
        }
    }

    private func labeledPicker(
    _ title: String,
    selection: Binding<String>,
    options: [String]
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {

            Picker(title, selection: selection) {
                ForEach(options, id: \.self) { item in
                    Text(item)
                        .tag(item)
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
    }

    private var actionButton: some View {
        HStack {
            Text("Register Kid")
                .font(.custom("Avenir Next", size: 16).weight(.semibold))
            Spacer()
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

    private var kidIdTrimmed: String {
        kidId.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var kidNameTrimmed: String {
        kidName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var mobileTrimmed: String {
        mobileNumber.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isKidIdValid: Bool {
        !kidIdTrimmed.isEmpty && kidIdTrimmed.allSatisfy { $0.isNumber }
    }

    private var isAgeValid: Bool {
        ageOptions.contains(kidAge)
    }

    private var isMobileValid: Bool {
        mobileTrimmed.count == 10 && mobileTrimmed.allSatisfy { $0.isNumber } && mobileTrimmed.first == "0"
    }

    private var canAttemptSave: Bool {
        !kidIdTrimmed.isEmpty && !kidNameTrimmed.isEmpty
    }

    private var isFormValid: Bool {
        canAttemptSave && isKidIdValid && isAgeValid && isMobileValid
    }

    private var validationMessage: String {
        if !isKidIdValid {
            return "Kid ID must contain numbers only."
        }
        if !isAgeValid {
            return "Age must be between 07 and 15."
        }
        if !isMobileValid {
            return "Mobile number must be 10 digits and start with 0."
        }
        return "Please complete all required fields."
    }
}

private extension String {
    var trimmedValue: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

@ViewBuilder
private func noAutoCap<V: View>(_ view: V) -> some View {
#if os(iOS)
    view.textInputAutocapitalization(.never)
#else
    view
#endif
}

@ViewBuilder
private func wordsAutoCap<V: View>(_ view: V) -> some View {
#if os(iOS)
    view.textInputAutocapitalization(.words)
#else
    view
#endif
}

@ViewBuilder
private func disableAutocorrect<V: View>(_ view: V) -> some View {
#if os(iOS)
    view.autocorrectionDisabled()
#else
    view
#endif
}

#Preview {
    RegisterKidView()
}
