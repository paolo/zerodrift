//
//  HistoryView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI
import SwiftData

enum TimeRange: String, CaseIterable, Identifiable {
    case week = "Last Week"
    case month = "Last Month"
    case quarter = "Last Quarter"
    case all = "All Time"

    var id: String { rawValue }

    var days: Int? {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .all: return nil
        }
    }
}

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ArchivedTask.completedAt, order: .reverse) private var allTasks: [ArchivedTask]

    @State private var selectedRange: TimeRange = .week
    @State private var tasksToShow: Int = 20

    private var filteredTasks: [ArchivedTask] {
        guard let days = selectedRange.days else {
            return allTasks
        }

        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return allTasks.filter { $0.completedAt >= cutoffDate }
    }

    private var paginatedTasks: [ArchivedTask] {
        Array(filteredTasks.prefix(tasksToShow))
    }

    private var groupedTasks: [Date: [ArchivedTask]] {
        Dictionary(grouping: paginatedTasks) { task in
            Calendar.current.startOfDay(for: task.completedAt)
        }
    }

    private var sortedDates: [Date] {
        groupedTasks.keys.sorted(by: >)
    }

    private var hasMoreTasks: Bool {
        filteredTasks.count > tasksToShow
    }

    var body: some View {
        NavigationStack {
            Group {
                if allTasks.isEmpty {
                    emptyStateView
                } else if filteredTasks.isEmpty {
                    noResultsView
                } else {
                    taskListView
                }
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Time Range", selection: $selectedRange) {
                            ForEach(TimeRange.allCases) { range in
                                Label(range.rawValue, systemImage: iconForRange(range))
                                    .tag(range)
                            }
                        }
                        .pickerStyle(.inline)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .onChange(of: selectedRange) { _, _ in
                        tasksToShow = 20 // Reset pagination when filter changes
                    }
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.badge.checkmark")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("No History Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Completed tasks will appear here after your daily reset")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    // MARK: - No Results

    private var noResultsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("No Tasks Found")
                .font(.title2)
                .fontWeight(.semibold)

            Text("No completed tasks in the selected time range")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    // MARK: - Task List

    private var taskListView: some View {
        List {
            ForEach(sortedDates, id: \.self) { date in
                Section {
                    ForEach(groupedTasks[date] ?? []) { task in
                        TaskRowView(task: task)
                    }
                } header: {
                    Text(formatSectionHeader(date))
                }
            }

            if hasMoreTasks {
                Section {
                    Button(action: loadMoreTasks) {
                        HStack {
                            Spacer()
                            Text("Load More")
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Section {
                VStack(spacing: 8) {
                    Text("\(paginatedTasks.count) of \(filteredTasks.count) tasks")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if filteredTasks.count > 0 {
                        Text("Keep making progress!")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Helper Methods

    private func iconForRange(_ range: TimeRange) -> String {
        switch range {
        case .week: return "calendar"
        case .month: return "calendar.badge.clock"
        case .quarter: return "calendar.badge.checkmark"
        case .all: return "infinity"
        }
    }

    private func loadMoreTasks() {
        withAnimation {
            tasksToShow += 20
        }
    }

    private func formatSectionHeader(_ date: Date) -> String {
        let calendar = Calendar.current

        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE" // Day name
            return formatter.string(from: date)
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .year) {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d" // e.g., "January 15"
            return formatter.string(from: date)
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d, yyyy" // e.g., "January 15, 2024"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Task Row View

struct TaskRowView: View {
    let task: ArchivedTask

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(.green)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)

                Text(formatTime(task.completedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "Completed at \(formatter.string(from: date))"
    }
}

// MARK: - Preview

#Preview("With Tasks") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ArchivedTask.self, configurations: config)

    // Add sample tasks - realistic daily tasks (1-3 per day, starting from yesterday)
    let context = container.mainContext
    let calendar = Calendar.current
    let sampleTasks = [
        // Yesterday
        ("Review pull requests", 1, 14, 30),
        ("Write documentation", 1, 16, 45),
        ("Fix authentication bug", 1, 18, 20),

        // 2 days ago
        ("Update dependencies", 2, 10, 15),
        ("Refactor API calls", 2, 15, 30),

        // 3 days ago
        ("Design new feature", 3, 9, 0),
        ("Team standup notes", 3, 11, 30),
        ("Deploy to staging", 3, 17, 45),

        // 4 days ago
        ("Code review feedback", 4, 13, 20),
        ("Update README", 4, 16, 10),

        // 5 days ago
        ("Fix responsive layout", 5, 10, 30),
        ("Add unit tests", 5, 14, 0),
        ("Client meeting prep", 5, 16, 45),

        // 6 days ago
        ("Implement dark mode", 6, 11, 20),
        ("Optimize database queries", 6, 15, 30),

        // 7 days ago
        ("Research new framework", 7, 9, 45),
        ("Bug triage session", 7, 13, 15),

        // Older tasks (for pagination testing)
        ("Sprint planning", 10, 10, 0),
        ("Performance optimization", 12, 14, 30),
        ("Security audit", 15, 11, 45),
        ("Refactor legacy code", 18, 16, 20),
        ("Update architecture docs", 20, 9, 30),
        ("Implement CI/CD pipeline", 25, 14, 0),
        ("Database migration", 28, 10, 15),
    ]

    for (title, daysAgo, hour, minute) in sampleTasks {
        let completedDate = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
        var components = calendar.dateComponents([.year, .month, .day], from: completedDate)
        components.hour = hour
        components.minute = minute
        let finalDate = calendar.date(from: components)!

        let task = ArchivedTask(
            title: title,
            createdAt: finalDate,
            completedAt: finalDate
        )
        context.insert(task)
    }

    return HistoryView()
        .modelContainer(container)
}

#Preview("Empty") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ArchivedTask.self, configurations: config)

    return HistoryView()
        .modelContainer(container)
}
