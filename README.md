# PathMind — AI Pathfinding Visualizer

PathMind is a beautiful interactive A* pathfinding visualizer built with SwiftUI and GameplayKit. Users tap cells on a grid to toggle walls, choose start and end points, and watch the app find the shortest path using GameplayKit's GKGridGraph.

## Features

- **Interactive Grid** — 14x20 grid where you can draw walls, set start/end points, and watch pathfinding in real time
- **A* Pathfinding** — Uses GameplayKit's GKGridGraph for guaranteed shortest-path A* computation
- **Step-by-step Animation** — BFS visited cells light up progressively, followed by the optimal path trace
- **Random Maze Generation** — Procedurally generates walls using GKARC4RandomSource with configurable density
- **State Machine** — Four distinct app states managed by GKStateMachine
- **Dark Mode UI** — Beautiful dark-themed SwiftUI interface with color-coded cells

## GameplayKit Features Demonstrated

| Feature | Usage |
|---|---|
| `GKGridGraph` + `GKGridGraphNode` | Computes A* shortest path across the configurable grid |
| `GKStateMachine` + `GKState` | Manages 4 app states: Idle, Searching, PathFound, NoPath |
| `GKARC4RandomSource` + `GKRandomDistribution` | Procedurally generates random maze walls |

## How to Use

1. **Draw Walls** — Select "Draw Wall" mode and tap cells to toggle walls on/off
2. **Set Start** — Select "Set Start" mode and tap a cell to move the green start point
3. **Set End** — Select "Set End" mode and tap a cell to move the red end point
4. **Find Path** — Tap "Find Path" to animate the A* search and highlight the shortest path
5. **Random Maze** — Tap "Random Maze" to procedurally generate walls; adjust density with the slider
6. **Reset** — Tap the reset button to clear everything and start over

## Cell Color Legend

- **Green** — Start cell
- **Red** — End cell
- **Gray** — Wall (impassable)
- **Blue tint** — Visited during BFS animation
- **Yellow/Orange gradient** — Optimal path found by A*
- **Dark** — Open/unvisited cell

## Architecture

This app follows strict MVVM architecture:

- **Models** (`GridCell.swift`, `PathGrid.swift`) — Pure value/reference types, no SwiftUI imports. `PathGrid` wraps `GKGridGraph` and exposes pathfinding and maze generation.
- **ViewModels** (`PathMindViewModel.swift`) — `@MainActor final class`, `ObservableObject`, `@Published` properties. Owns `PathGrid` and `GKStateMachine`, drives animation via async/await.
- **Views** (`ContentView`, `GridView`, `CellView`, `ControlPanelView`, `StatsView`) — SwiftUI only, no business logic.
- **States** (`IdleState`, `SearchingState`, `PathFoundState`, `NoPathState`) — `GKState` subclasses defining valid transitions.

## Apple Documentation

- [GKGridGraph](https://developer.apple.com/documentation/gameplaykit/gkgridgraph)
- [GKStateMachine](https://developer.apple.com/documentation/gameplaykit/gkstatemachine)
- [GKRandomSource](https://developer.apple.com/documentation/gameplaykit/gkrandomsource)
- [GKGridGraphNode](https://developer.apple.com/documentation/gameplaykit/gkgridgraphnode)

## Requirements

- iOS 16.2+
- Xcode 15+
- Swift 5.9
