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
                if tasks.isEmpty {
                    emptyStateView
                } else {
                    taskListView
                }

                Spacer()

                motivationalMessageView
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if tasks.count < maxTasks {
                        Button(action: {
                            isAddingTask = true
                        }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $isAddingTask) {
                addTaskSheet
            }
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

            Spacer()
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

    private var addTaskSheet: some View {
        NavigationStack {
            VStack {
                TextField("What do you want to accomplish today?", text: $newTaskTitle, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding()

                Spacer()
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        newTaskTitle = ""
                        isAddingTask = false
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addTask()
                    }
                    .fontWeight(.semibold)
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addTask() {
        let trimmedTitle = newTaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty, tasks.count < maxTasks else { return }

        withAnimation {
            let newTask = DailyTask(title: trimmedTitle)
            modelContext.insert(newTask)
            try? modelContext.save()
        }

        newTaskTitle = ""
        isAddingTask = false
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
