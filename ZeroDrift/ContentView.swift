//
//  ContentView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-28.
//

import SwiftUI

struct ContentView: View {
    
    /// Returns today's date formatted for short display (e.g., "Jan 8").
    private func todaysShortDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: Date())
    }
    
    var body: some View {
        TabView {
            TabSection("Views") {
                Tab {
                    TodayView()
                } label: {
                    Label("Today", systemImage: "\(todaysShortDateString()).calendar")
                }
                Tab("History", systemImage: "calendar.badge.checkmark") {
                    HistoryView()
                }
            }
            Tab("Settings", systemImage: "gear") {
                SettingsView()
            }
        }
    }
}

#Preview {
    ContentView()
}
