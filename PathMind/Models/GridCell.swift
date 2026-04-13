import Foundation

enum CellType: Equatable {
    case open
    case wall
    case start
    case end
    case path(index: Int)
    case visited
}

struct GridCell: Identifiable, Equatable {
    let id: String
    let row: Int
    let col: Int
    var type: CellType

    init(row: Int, col: Int, type: CellType = .open) {
        self.row = row
        self.col = col
        self.id = "\(row)-\(col)"
        self.type = type
    }
}
