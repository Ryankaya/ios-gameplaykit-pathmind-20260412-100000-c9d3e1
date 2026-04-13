import Foundation
import GameplayKit

final class PathGrid {
    let rows: Int
    let cols: Int
    private(set) var cells: [[GridCell]]
    private var graph: GKGridGraph<GKGridGraphNode>

    init(rows: Int, cols: Int) {
        self.rows = rows
        self.cols = cols
        self.cells = (0..<rows).map { r in
            (0..<cols).map { c in GridCell(row: r, col: c) }
        }
        self.graph = GKGridGraph(
            fromGridStartingAt: vector_int2(0, 0),
            width: Int32(cols),
            height: Int32(rows),
            diagonalsAllowed: false
        )
    }

    // MARK: - Cell Mutation

    func toggle(row: Int, col: Int) {
        guard row >= 0, row < rows, col >= 0, col < cols else { return }
        let current = cells[row][col].type
        switch current {
        case .wall:
            cells[row][col].type = .open
        case .open:
            cells[row][col].type = .wall
        default:
            break
        }
    }

    func setType(_ type: CellType, row: Int, col: Int) {
        guard row >= 0, row < rows, col >= 0, col < cols else { return }
        cells[row][col].type = type
    }

    func clearPath() {
        for r in 0..<rows {
            for c in 0..<cols {
                switch cells[r][c].type {
                case .path, .visited:
                    cells[r][c].type = .open
                default:
                    break
                }
            }
        }
    }

    func resetAll() {
        for r in 0..<rows {
            for c in 0..<cols {
                cells[r][c].type = .open
            }
        }
        cells[0][0].type = .start
        cells[rows - 1][cols - 1].type = .end
    }

    // MARK: - Random Maze

    func generateRandomMaze(density: Double = 0.3) {
        let rng = GKARC4RandomSource()
        let dist = GKRandomDistribution(randomSource: rng, lowestValue: 0, highestValue: 99)
        for r in 0..<rows {
            for c in 0..<cols {
                switch cells[r][c].type {
                case .start, .end:
                    continue
                default:
                    let roll = dist.nextInt()
                    cells[r][c].type = (Double(roll) / 100.0 < density) ? .wall : .open
                }
            }
        }
    }

    // MARK: - Pathfinding via GKGridGraph

    struct PathResult {
        let path: [(row: Int, col: Int)]
        let visitedOrder: [(row: Int, col: Int)]
    }

    func findPath(from start: (row: Int, col: Int), to end: (row: Int, col: Int)) -> PathResult? {
        // Rebuild graph with current wall state
        rebuildGraph()

        let startNode = graph.node(atGridPosition: vector_int2(Int32(start.col), Int32(start.row)))
        let endNode   = graph.node(atGridPosition: vector_int2(Int32(end.col),   Int32(end.row)))

        guard let s = startNode, let e = endNode else { return nil }

        let pathNodes = graph.findPath(from: s, to: e) as? [GKGridGraphNode] ?? []
        guard !pathNodes.isEmpty else { return nil }

        let path = pathNodes.map { (row: Int($0.gridPosition.y), col: Int($0.gridPosition.x)) }

        // BFS visited order for animation
        let visited = bfsVisited(from: start, to: end)

        return PathResult(path: path, visitedOrder: visited)
    }

    // MARK: - Private

    private func rebuildGraph() {
        // Start fresh
        graph = GKGridGraph(
            fromGridStartingAt: vector_int2(0, 0),
            width: Int32(cols),
            height: Int32(rows),
            diagonalsAllowed: false
        )
        // Remove wall nodes
        var wallNodes: [GKGridGraphNode] = []
        for r in 0..<rows {
            for c in 0..<cols {
                if cells[r][c].type == .wall {
                    if let node = graph.node(atGridPosition: vector_int2(Int32(c), Int32(r))) {
                        wallNodes.append(node)
                    }
                }
            }
        }
        graph.remove(wallNodes)
    }

    private func bfsVisited(from start: (row: Int, col: Int), to end: (row: Int, col: Int)) -> [(row: Int, col: Int)] {
        var visited: [(row: Int, col: Int)] = []
        var seen = Set<String>()
        var queue = [(start.row, start.col)]
        seen.insert("\(start.row)-\(start.col)")

        let dirs = [(-1,0),(1,0),(0,-1),(0,1)]
        while !queue.isEmpty {
            let (r, c) = queue.removeFirst()
            visited.append((r, c))
            if r == end.row && c == end.col { break }
            for (dr, dc) in dirs {
                let nr = r + dr
                let nc = c + dc
                let key = "\(nr)-\(nc)"
                guard nr >= 0, nr < rows, nc >= 0, nc < cols,
                      !seen.contains(key),
                      cells[nr][nc].type != .wall else { continue }
                seen.insert(key)
                queue.append((nr, nc))
            }
        }
        return visited
    }
}
