//
//  TaskManager.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//
//  Manages daily task reset logic, archiving completed tasks to SwiftData,
//  and handling carry-over of incomplete tasks based on user settings.
//

import Foundation
import SwiftData

@MainActor
class TaskManager {

    // MARK: - AppStorage Keys

    private static let lastResetDateKey = "lastResetDate"

    // MARK: - Check if Reset Needed

    /// Checks if a daily reset should be performed based on the last reset date and configured reset time
    static func shouldPerformReset(resetHour: Int, resetMinute: Int) -> Bool {
        let lastReset = getLastResetDate()
        let resetTime = getNextResetTime(hour: resetHour, minute: resetMinute, after: lastReset)

        return Date() >= resetTime
    }

    // MARK: - Perform Reset

    /// Performs the daily reset: archives completed tasks and optionally carries over incomplete tasks
    static func performReset(
        tasks: [DailyTask],
        carryOverIncomplete: Bool,
        modelContext: ModelContext
    ) {

        // Separate completed and incomplete tasks
        let completedTasks = tasks.filter { $0.isCompleted }
        let incompleteTasks = tasks.filter { !$0.isCompleted }

        // Archive completed tasks to SwiftData
        for task in completedTasks {
            let archivedTask = ArchivedTask(from: task)
            modelContext.insert(archivedTask)
        }

        // Delete completed tasks from DailyTask
        for task in completedTasks {
            modelContext.delete(task)
        }

        // Delete incomplete tasks if not carrying over
        if !carryOverIncomplete {
            for task in incompleteTasks {
                modelContext.delete(task)
            }
        }

        // Save SwiftData changes
        do {
            try modelContext.save()
        } catch {
            print("Error saving changes during reset: \(error)")
        }

        // Update last reset date
        saveLastResetDate(Date())
    }

    // MARK: - Last Reset Date Management

    private static func getLastResetDate() -> Date {
        if let timestamp = UserDefaults.standard.object(forKey: lastResetDateKey) as? TimeInterval {
            return Date(timeIntervalSince1970: timestamp)
        }
        // If no last reset date exists, return a date in the past
        return Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
    }

    private static func saveLastResetDate(_ date: Date) {
        UserDefaults.standard.set(date.timeIntervalSince1970, forKey: lastResetDateKey)
    }

    // MARK: - Helper Methods

    /// Calculates the next reset time after the given date
    private static func getNextResetTime(hour: Int, minute: Int, after date: Date) -> Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        components.hour = hour
        components.minute = minute
        components.second = 0

        guard var resetTime = calendar.date(from: components) else {
            return date
        }

        // If the reset time today has already passed, move to tomorrow
        if resetTime <= date {
            resetTime = calendar.date(byAdding: .day, value: 1, to: resetTime) ?? resetTime
        }

        return resetTime
    }

    /// Formats a reset time for display
    static func formattedResetTime(hour: Int, minute: Int) -> String {
        let date = UserSettings.timeToDate(hour: hour, minute: minute)
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
