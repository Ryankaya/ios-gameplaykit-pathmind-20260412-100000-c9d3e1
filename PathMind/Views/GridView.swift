import SwiftUI

struct GridView: View {
    @ObservedObject var vm: PathMindViewModel
    let cellSize: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            ForEach(0..<PathMindViewModel.rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<PathMindViewModel.cols, id: \.self) { col in
                        CellView(cell: vm.cells[row][col])
                            .frame(width: cellSize, height: cellSize)
                            .onTapGesture {
                                vm.cellTapped(row: row, col: col)
                            }
                    }
                }
            }
        }
        .padding(8)
        .background(Color(white: 0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
