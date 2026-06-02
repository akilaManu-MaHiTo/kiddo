//
//  StudentsAttendanceView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/23/26.
//

import SwiftUI

struct StudentsAttendanceView: View {
    @State private var records: [AttendanceRecord] = []

    private var groupedByDate: [(key: String, values: [AttendanceRecord])] {
        let grouped = Dictionary(grouping: records, by: { $0.attendanceDate })
        let sorted = grouped.sorted { $0.key > $1.key }
        return sorted.map { (key: $0.key, values: $0.value) }
    }

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    if records.isEmpty {
                        emptyState
                    } else {
                        ForEach(groupedByDate, id: \.key) { dateKey, items in
                            dateSection(dateKey: dateKey, items: items)
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Attendance")
        .onAppear {
            records = AttendanceStorage.load()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Student Attendance")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("View attendance by date and allergy counts.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("No attendance records")
                .font(.custom("Avenir Next", size: 18).weight(.semibold))
            Text("Mark attendance to see results here.")
                .font(.custom("Avenir Next", size: 13))
                .foregroundColor(.black.opacity(0.6))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func dateSection(dateKey: String, items: [AttendanceRecord]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(formattedDate(from: dateKey))
                .font(.custom("Avenir Next", size: 18).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))

            allergySummary(items: items)

            ForEach(items) { record in
                attendanceRow(record: record)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func allergySummary(items: [AttendanceRecord]) -> some View {
        let counts = allergyCounts(items: items)
        return VStack(alignment: .leading, spacing: 6) {
            Text("Allergy counts")
                .font(.custom("Avenir Next", size: 13).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            ForEach(counts, id: \.name) { entry in
                HStack {
                    Text(entry.name)
                        .font(.custom("Avenir Next", size: 12))
                        .foregroundColor(Color(NSColor.labelColor))
                    Spacer()
                    Text("\(entry.count)")
                        .font(.custom("Avenir Next", size: 12).weight(.semibold))
                        .foregroundColor(Color(NSColor.labelColor))
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 6)
        )
    }

    private func attendanceRow(record: AttendanceRecord) -> some View {
        let dietText = record.isVegetarian ? "Vegetarian" : "Non-vegetarian"
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.kidName)
                    .font(.custom("Avenir Next", size: 15).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))
                Text("Student ID: \(record.kidId) • \(record.kidAllergy) • \(dietText)")
                    .font(.custom("Avenir Next", size: 12))
                    .foregroundColor(Color(NSColor.labelColor))
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 6)
        )
    }

    private func formattedDate(from dateKey: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateKey) else { return dateKey }
        formatter.dateFormat = "EEEE, d MMM yyyy"
        return formatter.string(from: date)
    }

    private func allergyCounts(items: [AttendanceRecord]) -> [(name: String, count: Int)] {
        let counts = Dictionary(grouping: items, by: { $0.kidAllergy })
            .map { (name: $0.key, count: $0.value.count) }
        return counts.sorted { $0.name < $1.name }
    }
}

#Preview {
    StudentsAttendanceView()
}
