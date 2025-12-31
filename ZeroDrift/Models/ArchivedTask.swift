//
//  ArchivedTask.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//
//  SwiftData model for storing completed tasks after daily reset.
//  These tasks are displayed in the Past view for historical tracking.
//

import Foundation
import SwiftData

@Model
class ArchivedTask {
    var id: UUID
    var title: String
    var createdAt: Date
    var completedAt: Date

    init(id: UUID = UUID(), title: String, createdAt: Date, completedAt: Date) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    // Convenience initializer from DailyTask
    convenience init(from task: DailyTask) {
        self.init(
            id: task.id,
            title: task.title,
            createdAt: task.createdAt,
            completedAt: task.completedAt ?? Date()
        )
    }
}
