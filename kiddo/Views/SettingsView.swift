//
//  SettingsView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import SwiftUI

struct SettingsView: View {
    @State private var showClearAlert = false

    var body: some View {
        List {
            Section("Preferences") {
                Toggle("Notifications", isOn: .constant(true))
                Toggle("Emergency alerts", isOn: .constant(true))
            }

            Section("Data") {
                Button(role: .destructive) {
                    showClearAlert = true
                } label: {
                    Text("Clear all local data")
                }
            }

            Section("About") {
                LabeledContent("Version", value: "1.0")
                LabeledContent("Support", value: "support@kiddo.app")
            }
        }
        .navigationTitle("Settings")
        .alert("Clear all data?", isPresented: $showClearAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) {
                KidStorage.clear()
                AttendanceStorage.clear()
                MealStorage.clear()
            }
        } message: {
            Text("This will remove all saved kids, attendance records, and meals from this device.")
        }
    }
}

#Preview {
    SettingsView()
}
