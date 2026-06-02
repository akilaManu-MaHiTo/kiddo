//
//  LeftNavigationView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import SwiftUI

struct LeftNavigationView: View {
    @State private var selection: SidebarItem? = .home

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(SidebarItem.allCases) { item in
                    NavigationLink(value: item) {
                        Label(item.title, systemImage: item.systemImage)
                    }
                }
            }
            .navigationTitle("kiddo")
        } detail: {
            NavigationStack {
                detailView(for: selection ?? .home)
            }
        }
    }

    @ViewBuilder
    private func detailView(for item: SidebarItem) -> some View {
        switch item {
        case .home:
            HomeView()
                .navigationTitle("Home")
        case .registerKid:
            RegisterKidView()
        case .savedKids:
            SavedKidsView()
        case .attendance:
            StudentsAttendanceView()
        case .createMeal:
            CreateMealView()
        case .dailyMeal:
            DailyMealView()
        case .predictMeal:
            PredictMealView()
        case .settings:
            SettingsView()
        }
    }
}

private enum SidebarItem: String, CaseIterable, Identifiable {
    case home
    case registerKid
    case savedKids
    case attendance
    case createMeal
    case dailyMeal
    case predictMeal
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .registerKid:
            return "Register Kid"
        case .savedKids:
            return "Attendance Mark"
        case .attendance:
            return "Attendance"
        case .createMeal:
            return "Create Meal"
        case .dailyMeal:
            return "Daily Meal"
        case .predictMeal:
            return "Predict Meal"
        case .settings:
            return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .home:
            return "house"
        case .registerKid:
            return "person.badge.plus"
        case .savedKids:
            return "person.3"
        case .attendance:
            return "checkmark.circle"
        case .createMeal:
            return "square.and.pencil"
        case .dailyMeal:
            return "calendar.badge.clock"
        case .predictMeal:
            return "fork.knife"
        case .settings:
            return "gearshape"
        }
    }
}

#Preview {
    LeftNavigationView()
}
