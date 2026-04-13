import SwiftUI

struct ContentView: View {
    @StateObject private var vm = PathMindViewModel()

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let availableWidth = geo.size.width - 20
                let cellSize = floor((availableWidth - CGFloat(PathMindViewModel.cols + 1) * 2) / CGFloat(PathMindViewModel.cols))

                ScrollView {
                    VStack(spacing: 16) {
                        StatsView(
                            stateName: vm.stateName,
                            pathLength: vm.pathLength,
                            visitedCount: vm.visitedCount
                        )

                        if !vm.cells.isEmpty {
                            GridView(vm: vm, cellSize: cellSize)
                                .frame(maxWidth: .infinity)
                        }

                        ControlPanelView(vm: vm)

                        legendView
                    }
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("PathMind")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "point.3.connected.trianglepath.dotted")
                            .foregroundStyle(.orange)
                        Text("PathMind")
                            .font(.headline)
                    }
                }
            }
            .background(Color(white: 0.06).ignoresSafeArea())
            .preferredColorScheme(.dark)
        }
    }

    private var legendView: some View {
        HStack(spacing: 12) {
            legendItem(color: .green,                  label: "Start")
            legendItem(color: .red,                    label: "End")
            legendItem(color: Color(white: 0.42),      label: "Wall")
            legendItem(color: .blue.opacity(0.6),      label: "Visited")
            legendItem(color: .orange,                 label: "Path")
        }
        .padding(.horizontal)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 14, height: 14)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ContentView()
}
