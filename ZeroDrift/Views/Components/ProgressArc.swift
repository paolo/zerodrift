//
//  ProgressArc.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

struct ProgressArc: View {
    let completedTasks: Int
    let totalTasks: Int

    private let lineWidth: CGFloat = 6
    private let width: CGFloat = 100
    private let height: CGFloat = 50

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
            // Background arc
            ArcShape(progress: 1.0)
                .stroke(Color(.systemGray5), lineWidth: lineWidth)
                .frame(width: width, height: height)

            // Progress arc
            ArcShape(progress: progress)
                .stroke(
                    progressColor,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .frame(width: width, height: height)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)

            // Center text
            VStack(spacing: 2) {
                Text("\(completedTasks)/\(totalTasks)")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .offset(y: 10)
        }
    }
}

// MARK: - Arc Shape

private struct ArcShape: Shape {
    let progress: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let center = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = rect.width / 2
        let startAngle = Angle(degrees: 180)
        let endAngle = Angle(degrees: 180 + (180 * progress))

        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )

        return path
    }
}

#Preview("1 of 3") {
    VStack(spacing: 40) {
        ProgressArc(completedTasks: 1, totalTasks: 3)
        Text("1 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("1 of 2") {
    VStack(spacing: 40) {
        ProgressArc(completedTasks: 1, totalTasks: 2)
        Text("1 of 2 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("2 of 3") {
    VStack(spacing: 40) {
        ProgressArc(completedTasks: 2, totalTasks: 3)
        Text("2 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("All Complete") {
    VStack(spacing: 40) {
        ProgressArc(completedTasks: 3, totalTasks: 3)
        Text("All complete!")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}
