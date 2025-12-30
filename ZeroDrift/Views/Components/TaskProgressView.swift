//
//  TaskProgressView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//
//  A lightweight router that selects which progress style to display.
//  Each style is implemented in its own file and shares the same interface:
//  - CircularProgressRing: Activity ring-style circular progress
//  - ProgressArc: Semicircle arc progress indicator
//
//  To add a new progress style:
//  1. Create a new View file in Views/Components/
//  2. Ensure it has init(completedTasks: Int, totalTasks: Int)
//  3. Add a case to ProgressViewStyle enum
//  4. Add a case to the switch statement below
//

import SwiftUI

enum ProgressViewStyle: String, CaseIterable {
    case ring = "Circular Ring"
    case arc = "Progress Arc"
}

struct TaskProgressView: View {
    let completedTasks: Int
    let totalTasks: Int
    let style: ProgressViewStyle

    var body: some View {
        Group {
            switch style {
            case .ring:
                CircularProgressRing(completedTasks: completedTasks, totalTasks: totalTasks)
            case .arc:
                ProgressArc(completedTasks: completedTasks, totalTasks: totalTasks)
            }
        }
    }
}

// MARK: - Previews

#Preview("Circular Ring") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 1, totalTasks: 3, style: .ring)
        TaskProgressView(completedTasks: 1, totalTasks: 2, style: .ring)
        TaskProgressView(completedTasks: 2, totalTasks: 3, style: .ring)
        TaskProgressView(completedTasks: 3, totalTasks: 3, style: .ring)
    }
    .padding()
}

#Preview("Progress Arc") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 1, totalTasks: 3, style: .arc)
        TaskProgressView(completedTasks: 1, totalTasks: 2, style: .arc)
        TaskProgressView(completedTasks: 2, totalTasks: 3, style: .arc)
        TaskProgressView(completedTasks: 3, totalTasks: 3, style: .arc)
    }
    .padding()
}
