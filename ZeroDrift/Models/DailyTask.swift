//
//  DailyTask.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import Foundation
import SwiftData

@Model
class DailyTask {
    var id: UUID
    var title: String
    var createdAt: Date
    var completedAt: Date?

    // Computed property for compatibility with existing code
    var isCompleted: Bool {
        get { completedAt != nil }
        set {
            if newValue {
                completedAt = Date()
            } else {
                completedAt = nil
            }
        }
    }

    init(id: UUID = UUID(), title: String, createdAt: Date = Date(), completedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.completedAt = completedAt
    }
}
