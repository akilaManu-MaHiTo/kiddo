//
//  SavedKidsView.swift
//  kiddo
//
//  Created by Supun Liyanage on 5/22/26.
//

import SwiftUI

struct SavedKidsView: View {
    @State private var kids: [Kid] = []
    @State private var attendanceRecords: [AttendanceRecord] = []
    @State private var showAlreadyMarkedAlert = false
    @State private var showMarkedAlert = false

    private var activeCount: Int {
        kids.filter { $0.isActive }.count
    }

    private var inactiveCount: Int {
        kids.count - activeCount
    }

    private var currentDateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMM yyyy"
        return formatter.string(from: Date())
    }

    private var todayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private var hasMarkedToday: Bool {
        attendanceRecords.contains { $0.attendanceDate == todayKey }
    }

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    dateCard

                    Text("Student List")
                        .font(.custom("Avenir Next", size: 16).weight(.semibold))
                        .foregroundColor(Color(red: 0.17, green: 0.2, blue: 0.25))

                    if kids.isEmpty {
                        emptyState
                    } else {
                        VStack(spacing: 14) {
                            ForEach($kids) { $kid in
                                kidCard(kid: $kid)
                            }
                        }
                    }

                    summaryBar
                    markAttendanceButton
                }
                .padding(20)
            }
        }
        .navigationTitle("Student Register")
        .onAppear {
            kids = KidStorage.load()
            attendanceRecords = AttendanceStorage.load()
        }
        .onChange(of: kids) { _, updatedKids in
            KidStorage.save(updatedKids)
        }
        .alert("Attendance already marked", isPresented: $showAlreadyMarkedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You already marked attendance for today.")
        }
        .alert("Attendance saved", isPresented: $showMarkedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Today's attendance has been saved.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Student Register")
                .font(.custom("Avenir Next", size: 28).weight(.bold))
                .foregroundColor(Color(NSColor.labelColor))
            Text("Manage your registered students and mark attendance.")
                .font(.custom("Avenir Next", size: 14))
                .foregroundColor(Color(NSColor.labelColor))
        }
    }

    private var dateCard: some View {
        HStack {

            Image(systemName: "calendar")
                .font(.title3)
                .foregroundColor(Color(NSColor.labelColor))
                .padding(12)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            Text(currentDateText)
                .font(.custom("Avenir Next", size: 14).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black, radius: 12, x: 0, y: 8)
        )
    }

    private var summaryBar: some View {
        HStack(spacing: 16) {
            summaryItem(title: "Total Students", value: "\(kids.count)", color: .gray)
            summaryItem(title: "Present", value: "\(activeCount)", color: .green)
            summaryItem(title: "Absent", value: "\(inactiveCount)", color: .red)
        }
    }

    private var markAttendanceButton: some View {
        Button {
            markAttendance()
        } label: {
            Text(hasMarkedToday ? "Attendance Marked" : "Mark Attendance")
                .font(.custom("Avenir Next", size: 16).weight(.semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(hasMarkedToday ? Color.gray : Color(red: 0.26, green: 0.44, blue: 0.96))
                )
        }
        .buttonStyle(.plain)
        .disabled(hasMarkedToday)
    }

    private func summaryItem(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.custom("Avenir Next", size: 12).weight(.semibold))
                .foregroundColor(Color(NSColor.labelColor))
            Text(value)
                .font(.custom("Avenir Next", size: 15).weight(.semibold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill((Color(NSColor.windowBackgroundColor)))
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("No saved students yet")
                .font(.custom("Avenir Next", size: 18).weight(.semibold))
            Text("Add a student to see profiles here.")
                .font(.custom("Avenir Next", size: 13))
                .foregroundColor(.black.opacity(0.6))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.92))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 8)
        )
    }

    private func kidCard(kid: Binding<Kid>) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Circle()
                .fill(Color(red: 1.0, green: 0.74, blue: 0.78))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(initials(from: kid.wrappedValue.kidName))
                        .font(.custom("Avenir Next", size: 16).weight(.bold))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(kid.wrappedValue.kidName)
                    .font(.custom("Avenir Next", size: 16).weight(.semibold))
                    .foregroundColor(Color(NSColor.labelColor))
                Text("Student ID: \(kid.wrappedValue.kidId) • Age: \(kid.wrappedValue.kidAge)")
                    .font(.custom("Avenir Next", size: 12))
                    .foregroundColor(Color(NSColor.labelColor))
            }
            Spacer()
            Toggle(isOn: kid.isActive) {
                EmptyView()
            }
            .toggleStyle(.switch)
            .labelsHidden()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(NSColor.windowBackgroundColor))
                .shadow(color: .black.opacity(0.8), radius: 12, x: 0, y: 8)
        )
    }

    private func initials(from name: String) -> String {
        let components = name.split(separator: " ").map { String($0) }
        let initials = components.prefix(2).compactMap { $0.first }.map { String($0) }
        return initials.joined().uppercased()
    }

    private func markAttendance() {
        guard !hasMarkedToday else {
            showAlreadyMarkedAlert = true
            return
        }

        let todayRecords = kids
            .filter { $0.isActive }
            .map {
                AttendanceRecord(
                    id: UUID(),
                    attendanceDate: todayKey,
                    kidId: $0.kidId,
                    kidName: $0.kidName,
                    kidAllergy: $0.allergy,
                    isVegetarian: $0.isVegetarian
                )
            }

        attendanceRecords.append(contentsOf: todayRecords)
        AttendanceStorage.save(attendanceRecords)
        showMarkedAlert = true
    }
}

#Preview {
    SavedKidsView()
}
