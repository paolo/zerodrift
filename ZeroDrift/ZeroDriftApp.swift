//
//  ZeroDriftApp.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-28.
//

import SwiftUI
import SwiftData

@main
struct ZeroDriftApp: App {

    // MARK: - SwiftData Container

    let modelContainer: ModelContainer

    init() {
        do {
            // Configure SwiftData with DailyTask and ArchivedTask models
            modelContainer = try ModelContainer(
                for: DailyTask.self, ArchivedTask.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
