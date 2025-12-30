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
            Tab("Today", systemImage: "calendar.day.timeline.left") {
                Text("Today")
            }
            Tab("Past", systemImage: "calendar.badge.checkmark") {
                Text("Past")
            }
            Tab("Settings", systemImage: "gear") {
                Text("Today")
            }
        }
    }
}

#Preview {
    ContentView()
}
