//
//  ContentView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-28.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TabSection("Views") {
                Tab("Today", systemImage: "calendar.day.timeline.left") {
                    TodayView()
                }
                Tab("History", systemImage: "calendar.badge.checkmark") {
                    Text("History")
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
