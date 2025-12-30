//
//  TodayView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

struct TodayView: View {
    @State private var tasks: [DailyTask] = []
    @State private var newTaskTitle: String = ""
    @State private var isAddingTask: Bool = false
    @State private var currentMessage: String = ""

    private let maxTasks = 3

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
                updateMotivationalMessage()
            }
            .onChange(of: tasks.count) { _, _ in
                updateMotivationalMessage()
            }
            .onChange(of: tasks.filter({ $0.isCompleted }).count) { _, _ in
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
            ForEach($tasks) { $task in
                HStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            task.isCompleted.toggle()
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
                        task.isCompleted.toggle()
                    }
                }
            }
            .onDelete(perform: deleteTasks)
        }
        .listStyle(.plain)
    }

    private var motivationalMessageView: some View {
        VStack(spacing: 12) {
            Text(currentMessage)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.vertical, 20)

            if tasks.count > 0 {
                Text("\(tasks.count) of \(maxTasks) tasks")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding(.bottom, 8)
            }
        }
    }

    private var addTaskSheet: some View {
        NavigationStack {
            VStack {
                TextField("What do you want to accomplish?", text: $newTaskTitle, axis: .vertical)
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
            tasks.append(DailyTask(title: trimmedTitle))
        }

        newTaskTitle = ""
        isAddingTask = false
    }

    private func deleteTasks(at offsets: IndexSet) {
        withAnimation {
            tasks.remove(atOffsets: offsets)
        }
    }

    private func updateMotivationalMessage() {
        let completedCount = tasks.filter { $0.isCompleted }.count
        let state = MotivationalMessageProvider.determineState(
            totalTasks: tasks.count,
            completedTasks: completedCount,
            maxTasks: maxTasks
        )
        currentMessage = MotivationalMessageProvider.getMessage(for: state)
    }
}

#Preview {
    TodayView()
}
