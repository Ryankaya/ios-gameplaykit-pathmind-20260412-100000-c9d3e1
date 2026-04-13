import SwiftUI

struct ControlPanelView: View {
    @ObservedObject var vm: PathMindViewModel

    var body: some View {
        VStack(spacing: 12) {
            // Edit mode picker
            Picker("Mode", selection: $vm.editMode) {
                ForEach(PathMindViewModel.EditMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // Maze density slider
            HStack {
                Text("Maze Density")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $vm.mazeDensity, in: 0.1...0.55, step: 0.05)
                Text("\(Int(vm.mazeDensity * 100))%")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 36)
            }
            .padding(.horizontal)

            // Action buttons
            HStack(spacing: 12) {
                Button {
                    vm.generateMaze()
                } label: {
                    Label("Random Maze", systemImage: "wand.and.stars")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.purple)
                .disabled(vm.isAnimating)

                Button {
                    vm.findPath()
                } label: {
                    Label("Find Path", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(vm.isAnimating)

                Button {
                    vm.reset()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
                .disabled(vm.isAnimating)
            }
            .padding(.horizontal)
        }
    }
}
