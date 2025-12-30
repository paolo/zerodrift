//
//  DailyTask.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import Foundation

struct DailyTask: Identifiable {
    let id = UUID()
    var title: String
    var isCompleted: Bool = false
}
