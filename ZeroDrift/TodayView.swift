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
    @State private var editingTaskId: DailyTask.ID? = nil
    @State private var editingTaskTitle: String = ""
    @FocusState private var isTextFieldFocused: Bool
    @FocusState private var editingFocusedTaskId: DailyTask.ID?
    @AppStorage("maxDailyTasks") private var maxTasks: Int = UserSettings.defaultMaxDailyTasks
    @AppStorage("progressViewStyle") private var progressStyleRaw: String = UserSettings.defaultProgressStyle.rawValue
    @AppStorage("carryOverIncompleteTasks") private var carryOverIncompleteTasks: Bool = UserSettings.defaultCarryOver
    @AppStorage("dailyResetHour") private var dailyResetHour: Int = UserSettings.defaultResetHour
    @AppStorage("dailyResetMinute") private var dailyResetMinute: Int = UserSettings.defaultResetMinute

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
            .onChange(of: editingFocusedTaskId) { _, focusedId in
                if focusedId == nil, let taskId = editingTaskId {
                    if let task = tasks.first(where: { $0.id == taskId }) {
                        saveEditingTask(task)
                    }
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

                    if editingTaskId == task.id {
                        TextField("Task", text: $editingTaskTitle)
                            .font(.body)
                            .focused($editingFocusedTaskId, equals: task.id)
                            .submitLabel(.done)
                            .onChange(of: editingTaskTitle) { _, newValue in
                                if newValue.count > 150 {
                                    editingTaskTitle = String(newValue.prefix(150))
                                }
                            }
                            .onSubmit {
                                saveEditingTask(task)
                            }
                            .onAppear {
                                editingFocusedTaskId = task.id
                            }
                    } else {
                        Text(task.title)
                            .font(.body)
                            .strikethrough(task.isCompleted)
                            .foregroundStyle(task.isCompleted ? .secondary : .primary)
                    }

                    Spacer()
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
                .onTapGesture {
                    if editingTaskId != task.id {
                        withAnimation(.spring(response: 0.3)) {
                            toggleTaskCompletion(task)
                        }
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        deleteTask(task)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading, allowsFullSwipe: false) {
                    Button {
                        startEditingTask(task)
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.blue)
                }
            }

            // Inline new task row
            if tasks.count < maxTasks {
                HStack(spacing: 16) {
                    Image(systemName: "circle")
                        .font(.system(size: 24))
                        .foregroundStyle(.secondary)

                    if isAddingTask {
                        TextField("Add a task for today", text: $newTaskTitle)
                            .font(.body)
                            .focused($isTextFieldFocused)
                            .submitLabel(.done)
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

    private func startEditingTask(_ task: DailyTask) {
        editingTaskId = task.id
        editingTaskTitle = task.title
    }

    private func saveEditingTask(_ task: DailyTask) {
        let trimmedTitle = editingTaskTitle.trimmingCharacters(in: .whitespaces)

        // Reset editing state
        editingTaskId = nil
        editingTaskTitle = ""
        editingFocusedTaskId = nil

        // If empty, delete the task
        if trimmedTitle.isEmpty {
            withAnimation {
                modelContext.delete(task)
                try? modelContext.save()
            }
        } else if trimmedTitle != task.title {
            // Only save if changed
            withAnimation {
                task.title = trimmedTitle
                try? modelContext.save()
            }
        }
    }

    private func deleteTask(_ task: DailyTask) {
        withAnimation {
            modelContext.delete(task)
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
