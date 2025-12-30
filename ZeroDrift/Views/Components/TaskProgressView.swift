//
//  TaskProgressView.swift
//  ZeroDrift
//
//  Created by Paolo Castro on 2025-12-29.
//

import SwiftUI

enum ProgressViewStyle: String, CaseIterable {
    case ring = "Circular Ring"
    case arc = "Progress Arc"
}

struct TaskProgressView: View {
    let completedTasks: Int
    let totalTasks: Int
    let style: ProgressViewStyle

    private var progress: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }

    var body: some View {
        Group {
            switch style {
            case .ring:
                CircularProgressRing(progress: progress, completedTasks: completedTasks, totalTasks: totalTasks)
            case .arc:
                ProgressArc(progress: progress, completedTasks: completedTasks, totalTasks: totalTasks)
            }
        }
    }
}

// MARK: - Circular Progress Ring
struct CircularProgressRing: View {
    let progress: Double
    let completedTasks: Int
    let totalTasks: Int

    private let lineWidth: CGFloat = 8
    private let size: CGFloat = 60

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
}

// MARK: - Progress Arc
struct ProgressArc: View {
    let progress: Double
    let completedTasks: Int
    let totalTasks: Int

    private let lineWidth: CGFloat = 6
    private let width: CGFloat = 100
    private let height: CGFloat = 50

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
}

// MARK: - Arc Shape
struct ArcShape: Shape {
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

// MARK: - Previews
#Preview("Circular Ring - 1 of 3") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 1, totalTasks: 3, style: .ring)
        Text("1 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("Circular Ring - 2 of 3") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 2, totalTasks: 3, style: .ring)
        Text("2 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("Circular Ring - All Complete") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 3, totalTasks: 3, style: .ring)
        Text("All complete!")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("Progress Arc - 1 of 3") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 1, totalTasks: 3, style: .arc)
        Text("1 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("Progress Arc - 2 of 3") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 2, totalTasks: 3, style: .arc)
        Text("2 of 3 complete")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}

#Preview("Progress Arc - All Complete") {
    VStack(spacing: 40) {
        TaskProgressView(completedTasks: 3, totalTasks: 3, style: .arc)
        Text("All complete!")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
    .padding()
}
