import Foundation
import GameplayKit
import SwiftUI

@MainActor
final class PathMindViewModel: ObservableObject {
    static let rows = 20
    static let cols = 14

    @Published private(set) var cells: [[GridCell]] = []
    @Published private(set) var stateName: String = "Idle"
    @Published private(set) var pathLength: Int = 0
    @Published private(set) var visitedCount: Int = 0
    @Published private(set) var isAnimating: Bool = false
    @Published var mazeDensity: Double = 0.30
    @Published var editMode: EditMode = .wall

    enum EditMode: String, CaseIterable {
        case wall    = "Draw Wall"
        case start   = "Set Start"
        case end     = "Set End"
    }

    private let grid: PathGrid
    private let stateMachine: GKStateMachine

    private var startCell = (row: 0, col: 0)
    private var endCell   = (row: PathMindViewModel.rows - 1, col: PathMindViewModel.cols - 1)

    init() {
        grid = PathGrid(rows: PathMindViewModel.rows, cols: PathMindViewModel.cols)

        let idle      = IdleState()
        let searching = SearchingState()
        let found     = PathFoundState()
        let noPath    = NoPathState()
        stateMachine  = GKStateMachine(states: [idle, searching, found, noPath])

        grid.resetAll()
        stateMachine.enter(IdleState.self)
        syncCells()
    }

    // MARK: - Public API

    func cellTapped(row: Int, col: Int) {
        guard !isAnimating else { return }
        switch editMode {
        case .wall:
            grid.toggle(row: row, col: col)
        case .start:
            grid.setType(.open, row: startCell.row, col: startCell.col)
            startCell = (row, col)
            grid.setType(.start, row: row, col: col)
        case .end:
            grid.setType(.open, row: endCell.row, col: endCell.col)
            endCell = (row, col)
            grid.setType(.end, row: row, col: col)
        }
        syncCells()
    }

    func findPath() {
        guard !isAnimating else { return }
        guard stateMachine.enter(SearchingState.self) else { return }
        stateName = "Searching\u{2026}"
        isAnimating = true

        grid.clearPath()
        syncCells()

        Task {
            // Run heavy work off main thread
            let result = await Task.detached(priority: .userInitiated) { [grid, startCell, endCell] in
                grid.findPath(from: startCell, to: endCell)
            }.value

            await animateResult(result)
        }
    }

    func generateMaze() {
        guard !isAnimating else { return }
        grid.generateRandomMaze(density: mazeDensity)
        // Restore start/end
        grid.setType(.start, row: startCell.row, col: startCell.col)
        grid.setType(.end,   row: endCell.row,   col: endCell.col)
        syncCells()
        pathLength = 0
        visitedCount = 0
    }

    func reset() {
        guard !isAnimating else { return }
        startCell = (0, 0)
        endCell   = (PathMindViewModel.rows - 1, PathMindViewModel.cols - 1)
        grid.resetAll()
        syncCells()
        pathLength = 0
        visitedCount = 0
        stateMachine.enter(IdleState.self)
        stateName = "Idle"
    }

    // MARK: - Private

    private func animateResult(_ result: PathGrid.PathResult?) async {
        guard let result else {
            stateMachine.enter(NoPathState.self)
            stateName = "No Path"
            isAnimating = false
            return
        }

        visitedCount = result.visitedOrder.count

        // Animate BFS visited cells
        for (idx, cell) in result.visitedOrder.enumerated() {
            let inPath = result.path.contains(where: { $0.row == cell.row && $0.col == cell.col })
            if !inPath {
                let isSpecial = (cell == (startCell.row, startCell.col)) || (cell == (endCell.row, endCell.col))
                if !isSpecial {
                    grid.setType(.visited, row: cell.row, col: cell.col)
                }
            }
            if idx % 3 == 0 { syncCells() }
            try? await Task.sleep(nanoseconds: 8_000_000) // 8ms per step
        }

        // Animate path
        for (idx, cell) in result.path.enumerated() {
            let isSpecial = (cell.row == startCell.row && cell.col == startCell.col) ||
                            (cell.row == endCell.row   && cell.col == endCell.col)
            if !isSpecial {
                grid.setType(.path(index: idx), row: cell.row, col: cell.col)
            }
            syncCells()
            try? await Task.sleep(nanoseconds: 30_000_000) // 30ms per step
        }

        pathLength = result.path.count
        stateMachine.enter(PathFoundState.self)
        stateName = "Path Found \u{2713}"
        isAnimating = false
    }

    private func syncCells() {
        cells = grid.cells
    }
}
