//
//  MotivationalMessages.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import Foundation

enum TaskState {
    case canAddMore          // 0-2 tasks, none complete
    case allDefinedNotStarted // 3 tasks, none complete
    case inProgress          // Some tasks complete, but not all
    case allComplete         // All tasks complete
}

struct MotivationalMessageProvider {

    // MARK: - Scenario 1: Can Add More Tasks (0-2 tasks, none complete)
    private static let invitationMessages = [
        "What will move you forward today?",
        "Pick something meaningful. You've got this.",
        "Small steps lead to big changes.",
        "What's one thing you can accomplish today?",
        "Progress begins with a single task.",
        "Choose something that matters to you.",
        "What would make today feel complete?",
        "Start with something achievable.",
        "Every journey starts with one step.",
        "What's worth your focus today?",
        "Pick a task that excites you.",
        "What will bring you closer to your goals?",
        "Choose progress over perfection.",
        "What deserves your energy today?",
        "Small wins build momentum.",
        "What's one thing you'd love to finish today?",
        "Keep it simple, keep it real.",
        "What would future you thank you for?",
        "Focus on what you can control.",
        "What's your priority today?"
    ]

    // MARK: - Scenario 2: All Tasks Defined, None Complete (3 tasks, none complete)
    private static let encouragementMessages = [
        "Ready when you are. No rush.",
        "Three solid choices. Take your time.",
        "Your tasks are waiting, but so is patience.",
        "One step at a time works just fine.",
        "Start anywhere. Each task matters.",
        "You've planned well. Now just begin.",
        "Take a breath, then dive in.",
        "No pressure, just progress.",
        "When you're ready, they're here.",
        "Start with what feels right.",
        "You've got a clear path ahead.",
        "Three tasks, your pace, your way.",
        "The hardest part is often just starting.",
        "Pick one and let momentum build.",
        "You've set yourself up for success.",
        "Begin where it feels natural.",
        "Your goals are clear. Trust the process.",
        "Ready to make today count?",
        "Start small, finish strong.",
        "One task at a time is all it takes."
    ]

    // MARK: - Scenario 3: Some Tasks Complete (progress made)
    private static let progressMessages = [
        "Look at you go! Keep the momentum.",
        "Progress! Each step counts.",
        "You're doing it. Keep moving forward.",
        "Nice work! Finish strong.",
        "That's progress right there.",
        "You're closer than you were this morning.",
        "Momentum is building. Keep it up.",
        "Every checkmark is a win.",
        "You're making it happen.",
        "That's the spirit. Keep going.",
        "Look how far you've come already.",
        "You're on a roll. Don't stop now.",
        "Progress over perfection, always.",
        "Each task completed is a step forward.",
        "You're doing the work. Respect.",
        "This is what progress looks like.",
        "Keep that energy going.",
        "You've got this. Finish what you started.",
        "Momentum builds with every checkmark.",
        "You're closer to the finish line."
    ]

    // MARK: - Scenario 4: All Tasks Complete
    private static let celebrationMessages = [
        "All done! You moved forward today.",
        "That's a wrap. Well deserved rest awaits.",
        "You did it. Tomorrow is another chance.",
        "Complete. You earned this moment.",
        "All checked off. Today was yours.",
        "Done and dusted. Take a bow.",
        "You showed up and delivered. Nice.",
        "Three for three. That's how it's done.",
        "Task master. You crushed it.",
        "Nothing left but to celebrate.",
        "You made progress today. That matters.",
        "All finished. Go enjoy the rest of your day.",
        "Every task completed. You earned this.",
        "Done. Now rest and recharge.",
        "You followed through. That's powerful.",
        "Clean sweep. Tomorrow's a new canvas.",
        "Completed. You're building momentum.",
        "All done. See you tomorrow, champion.",
        "That's commitment. Well done.",
        "You finished what you started. Respect."
    ]

    // MARK: - Get Random Message
    static func getMessage(for state: TaskState) -> String {
        let messages: [String]

        switch state {
        case .canAddMore:
            messages = invitationMessages
        case .allDefinedNotStarted:
            messages = encouragementMessages
        case .inProgress:
            messages = progressMessages
        case .allComplete:
            messages = celebrationMessages
        }

        return messages.randomElement() ?? ""
    }

    // MARK: - Determine State
    static func determineState(totalTasks: Int, completedTasks: Int, maxTasks: Int) -> TaskState {
        // Priority 1: All tasks complete
        if totalTasks > 0 && completedTasks == totalTasks {
            return .allComplete
        }

        // Priority 2: Some progress made
        if completedTasks > 0 && completedTasks < totalTasks {
            return .inProgress
        }

        // Priority 3: All tasks defined but none complete
        if totalTasks == maxTasks && completedTasks == 0 {
            return .allDefinedNotStarted
        }

        // Priority 4: Can add more tasks (0-2 tasks, none complete)
        return .canAddMore
    }
}
