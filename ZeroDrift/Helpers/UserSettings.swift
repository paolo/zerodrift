//
//  UserSettings.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//
//  Centralized settings management using AppStorage.
//  All user preferences are stored here with default values.
//

import Foundation
import SwiftUI

struct UserSettings {

    // MARK: - Storage Keys

    private enum Keys {
        static let maxDailyTasks = "maxDailyTasks"
        static let progressStyle = "progressViewStyle"
        static let carryOverIncompleteTasks = "carryOverIncompleteTasks"
        static let dailyResetHour = "dailyResetHour"
        static let dailyResetMinute = "dailyResetMinute"
        static let notificationsEnabled = "notificationsEnabled"
        static let notificationHour = "notificationHour"
        static let notificationMinute = "notificationMinute"
    }

    // MARK: - Default Values

    static let defaultMaxDailyTasks: Int = 3
    static let defaultProgressStyle: ProgressViewStyle = .ring
    static let defaultCarryOver: Bool = true
    static let defaultResetHour: Int = 0  // Midnight
    static let defaultResetMinute: Int = 0
    static let defaultNotificationsEnabled: Bool = false
    static let defaultNotificationHour: Int = 9  // 9 AM
    static let defaultNotificationMinute: Int = 0

    // MARK: - Helper Methods

    /// Converts hour and minute to a Date (using today as base)
    static func timeToDate(hour: Int, minute: Int) -> Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = hour
        components.minute = minute
        return calendar.date(from: components) ?? Date()
    }

    /// Extracts hour and minute from a Date
    static func dateToTime(_ date: Date) -> (hour: Int, minute: Int) {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        return (hour, minute)
    }
}

// MARK: - AppStorage Property Wrappers

extension UserSettings {

    /// Progress indicator style (ring or arc)
    struct ProgressStyleKey: RawRepresentable {
        var rawValue: String

        init?(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}
