//
//  TodayView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

struct DailyTask: Identifiable {
    let id = UUID()
    var title: String
    var isCompleted: Bool = false
}

struct TodayView: View {
    @State private var tasks: [DailyTask] = []
    @State private var newTaskTitle: String = ""
    @State private var isAddingTask: Bool = false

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

                if tasks.count < maxTasks {
                    addTaskButton
                }
            }
            .navigationTitle("Today")
            .sheet(isPresented: $isAddingTask) {
                addTaskSheet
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

            Text("Add up to \(maxTasks) tasks to make progress today")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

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

    private var addTaskButton: some View {
        VStack {
            Button(action: {
                isAddingTask = true
            }) {
                Label("Add Task", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
            }
            .padding()

            if tasks.count > 0 {
                Text("\(tasks.count) of \(maxTasks) tasks")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.bottom)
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
}

#Preview {
    TodayView()
}
