import SwiftUI

struct StatsView: View {
    let stateName: String
    let pathLength: Int
    let visitedCount: Int

    var body: some View {
        HStack(spacing: 20) {
            statBadge(title: "State", value: stateName, color: stateColor)
            statBadge(title: "Path", value: pathLength > 0 ? "\(pathLength) steps" : "\u{2014}", color: .orange)
            statBadge(title: "Visited", value: visitedCount > 0 ? "\(visitedCount) cells" : "\u{2014}", color: .blue)
        }
        .padding(.horizontal)
    }

    private func statBadge(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var stateColor: Color {
        switch stateName {
        case "Path Found \u{2713}": return .green
        case "No Path":             return .red
        case "Searching\u{2026}":   return .yellow
        default:                    return .secondary
        }
    }
}
