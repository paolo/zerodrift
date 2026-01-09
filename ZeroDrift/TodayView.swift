//
//  TodayView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyTask.createdAt) private var tasks: [DailyTask]
    @State private var newTaskTitle: String = ""
    @State private var isAddingTask: Bool = false
    @State private var currentMessage: String = ""
    @FocusState private var isTextFieldFocused: Bool
    @AppStorage("progressViewStyle") private var progressStyleRaw: String = UserSettings.defaultProgressStyle.rawValue
    @AppStorage("carryOverIncompleteTasks") private var carryOverIncompleteTasks: Bool = UserSettings.defaultCarryOver
    @AppStorage("dailyResetHour") private var dailyResetHour: Int = UserSettings.defaultResetHour
    @AppStorage("dailyResetMinute") private var dailyResetMinute: Int = UserSettings.defaultResetMinute

    private let maxTasks = 3

    private var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }

    private var progressViewStyle: ProgressViewStyle {
        ProgressViewStyle(rawValue: progressStyleRaw) ?? .ring
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if tasks.isEmpty && !isAddingTask {
                    emptyStateView
                } else {
                    taskListView
                }

                Spacer()

                motivationalMessageView
            }
            .navigationTitle("Today")
            .onAppear {
                checkAndPerformResetIfNeeded()
                updateMotivationalMessage()
            }
            .onChange(of: tasks.count) { _, _ in
                updateMotivationalMessage()
            }
            .onChange(of: completedTasksCount) { _, _ in
                updateMotivationalMessage()
            }
            .onChange(of: isTextFieldFocused) { _, isFocused in
                if !isFocused && isAddingTask {
                    addTask()
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("No tasks yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Tap to add your first task")
                .font(.body)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isAddingTask = true
        }
    }

    private var taskListView: some View {
        List {
            ForEach(tasks) { task in
                HStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            toggleTaskCompletion(task)
                        }
                    }) {
                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 24))
                            .foregroundStyle(task.isCompleted ? .green : .secondary)
                    }
                    .buttonStyle(.plain)

                    Text(task.title)
                        .font(.body)
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)

                    Spacer()
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.spring(response: 0.3)) {
                        toggleTaskCompletion(task)
                    }
                }
            }
            .onDelete(perform: deleteTasks)

            // Inline new task row
            if tasks.count < maxTasks {
                HStack(spacing: 16) {
                    Image(systemName: "circle")
                        .font(.system(size: 24))
                        .foregroundStyle(.secondary)

                    if isAddingTask {
                        TextField("What do you want to accomplish today?", text: $newTaskTitle)
                            .font(.body)
                            .focused($isTextFieldFocused)
                            .onChange(of: newTaskTitle) { _, newValue in
                                if newValue.count > 150 {
                                    newTaskTitle = String(newValue.prefix(150))
                                }
                            }
                            .onSubmit {
                                addTask()
                            }
                            .onAppear {
                                isTextFieldFocused = true
                            }
                    } else {
                        Text("Add Task")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
                .onTapGesture {
                    if !isAddingTask {
                        isAddingTask = true
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    private var motivationalMessageView: some View {
        VStack(spacing: 20) {
            if completedTasksCount > 0 {
                TaskProgressView(
                    completedTasks: completedTasksCount,
                    totalTasks: tasks.count,
                    style: progressViewStyle
                )
                .padding(.bottom, 8)
            }

            Text(currentMessage)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 24)
        }
    }

    private func addTask() {
        let trimmedTitle = newTaskTitle.trimmingCharacters(in: .whitespaces)

        // Reset state
        newTaskTitle = ""
        isAddingTask = false
        isTextFieldFocused = false

        // Only create task if title is not empty
        guard !trimmedTitle.isEmpty, tasks.count < maxTasks else { return }

        withAnimation {
            let newTask = DailyTask(title: trimmedTitle)
            modelContext.insert(newTask)
            try? modelContext.save()
        }
    }

    private func deleteTasks(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(tasks[index])
            }
            try? modelContext.save()
        }
    }

    private func toggleTaskCompletion(_ task: DailyTask) {
        task.isCompleted.toggle()
        try? modelContext.save()
    }

    private func updateMotivationalMessage() {
        let state = MotivationalMessageProvider.determineState(
            totalTasks: tasks.count,
            completedTasks: completedTasksCount,
            maxTasks: maxTasks
        )
        currentMessage = MotivationalMessageProvider.getMessage(for: state)
    }

    private func checkAndPerformResetIfNeeded() {
        if TaskManager.shouldPerformReset(resetHour: dailyResetHour, resetMinute: dailyResetMinute) {
            withAnimation {
                TaskManager.performReset(
                    tasks: tasks,
                    carryOverIncomplete: carryOverIncompleteTasks,
                    modelContext: modelContext
                )
            }
        }
    }
}

#Preview {
    TodayView()
}
