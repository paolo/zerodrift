//
//  SettingsView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

struct SettingsView: View {

    // MARK: - AppStorage

    @AppStorage("maxDailyTasks") private var maxDailyTasks: Int = UserSettings.defaultMaxDailyTasks
    @AppStorage("progressViewStyle") private var progressStyleRaw: String = UserSettings.defaultProgressStyle.rawValue
    @AppStorage("carryOverIncompleteTasks") private var carryOverIncompleteTasks: Bool = UserSettings.defaultCarryOver
    @AppStorage("dailyResetHour") private var dailyResetHour: Int = UserSettings.defaultResetHour
    @AppStorage("dailyResetMinute") private var dailyResetMinute: Int = UserSettings.defaultResetMinute
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = UserSettings.defaultNotificationsEnabled
    @AppStorage("notificationHour") private var notificationHour: Int = UserSettings.defaultNotificationHour
    @AppStorage("notificationMinute") private var notificationMinute: Int = UserSettings.defaultNotificationMinute

    // MARK: - State

    @State private var dailyResetTime: Date = Date()
    @State private var notificationTime: Date = Date()

    // MARK: - Computed Properties

    private var progressStyle: ProgressViewStyle {
        get { ProgressViewStyle(rawValue: progressStyleRaw) ?? .ring }
        set { progressStyleRaw = newValue.rawValue }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                taskLimitSection
                appearanceSection
                tasksSection
                notificationsSection
                aboutSection
            }
            .navigationTitle("Settings")
            .onAppear {
                loadTimes()
            }
        }
    }

    // MARK: - Sections

    private var taskLimitSection: some View {
        Section {
            Stepper("Maximum Daily Tasks: \(maxDailyTasks)", value: $maxDailyTasks, in: 3...10)
        } header: {
            Text("Task Limit")
        } footer: {
            Text("Set the maximum number of tasks you can add each day (3-10 tasks).")
        }
    }

    private var appearanceSection: some View {
        Section {
            Picker("Progress Indicator", selection: $progressStyleRaw) {
                ForEach(ProgressViewStyle.allCases, id: \.rawValue) { style in
                    HStack {
                        Text(style.rawValue)
                        Spacer()
                        progressPreview(for: style)
                    }
                    .tag(style.rawValue)
                }
            }
        } header: {
            Text("Appearance")
        } footer: {
            Text("Choose how your progress is displayed when tasks are completed.")
        }
    }

    private var tasksSection: some View {
        Section {
            Toggle("Carry Over Incomplete Tasks", isOn: $carryOverIncompleteTasks)

            DatePicker(
                "Daily Reset Time",
                selection: $dailyResetTime,
                displayedComponents: .hourAndMinute
            )
            .onChange(of: dailyResetTime) { _, newValue in
                let (hour, minute) = UserSettings.dateToTime(newValue)
                dailyResetHour = hour
                dailyResetMinute = minute
            }
        } header: {
            Text("Tasks")
        } footer: {
            Text(carryOverIncompleteTasks ?
                 "Incomplete tasks will automatically move to the next day. Your tasks reset at \(formattedTime(hour: dailyResetHour, minute: dailyResetMinute))." :
                 "Each day starts fresh. Incomplete tasks won't carry over. Your tasks reset at \(formattedTime(hour: dailyResetHour, minute: dailyResetMinute)).")
        }
    }

    private var notificationsSection: some View {
        Section {
            Toggle("Daily Reminder", isOn: $notificationsEnabled)

            if notificationsEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: $notificationTime,
                    displayedComponents: .hourAndMinute
                )
                .onChange(of: notificationTime) { _, newValue in
                    let (hour, minute) = UserSettings.dateToTime(newValue)
                    notificationHour = hour
                    notificationMinute = minute
                }
            }
        } header: {
            Text("Notifications")
        } footer: {
            if notificationsEnabled {
                Text("You'll receive a reminder at \(formattedTime(hour: notificationHour, minute: notificationMinute)) to check your tasks.")
            } else {
                Text("Enable to receive daily reminders to check your tasks.")
            }
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("About")
        } footer: {
            Text("Zero Drift - A simple, progress-oriented task list. Focus on what matters.")
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
        }
    }

    // MARK: - Helper Views

    @ViewBuilder
    private func progressPreview(for style: ProgressViewStyle) -> some View {
        TaskProgressView(
            completedTasks: 2,
            totalTasks: 3,
            style: style
        )
        .scaleEffect(0.4)
        .frame(width: 30, height: 30)
    }

    // MARK: - Helper Methods

    private func loadTimes() {
        dailyResetTime = UserSettings.timeToDate(hour: dailyResetHour, minute: dailyResetMinute)
        notificationTime = UserSettings.timeToDate(hour: notificationHour, minute: notificationMinute)
    }

    private func formattedTime(hour: Int, minute: Int) -> String {
        let date = UserSettings.timeToDate(hour: hour, minute: minute)
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    SettingsView()
}
