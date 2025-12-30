//
//  CircularProgressRing.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

struct CircularProgressRing: View {
    let completedTasks: Int
    let totalTasks: Int

    private let lineWidth: CGFloat = 8
    private let size: CGFloat = 60

    private var progress: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }

    private var progressColor: Color {
        switch completedTasks {
        case totalTasks:
            return .green
        case 1..<totalTasks:
            return .blue
        default:
            return .gray
        }
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color(.systemGray5), lineWidth: lineWidth)
                .frame(width: size, height: size)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    progressColor,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)

            // Center text
            VStack(spacing: 2) {
                Text("\(completedTasks)")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)

                Text("of \(totalTasks)")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("1 of 3") {
    VStack(spacing: 40) {
        CircularProgressRing(completedTasks: 1, totalTasks: 3)
        Text("1 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("1 of 2") {
    VStack(spacing: 40) {
        CircularProgressRing(completedTasks: 1, totalTasks: 2)
        Text("1 of 2 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("2 of 3") {
    VStack(spacing: 40) {
        CircularProgressRing(completedTasks: 2, totalTasks: 3)
        Text("2 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("All Complete") {
    VStack(spacing: 40) {
        CircularProgressRing(completedTasks: 3, totalTasks: 3)
        Text("All complete!")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}
