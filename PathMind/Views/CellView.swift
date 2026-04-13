import SwiftUI

struct CellView: View {
    let cell: GridCell

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(fillColor)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
            )
            .animation(.easeInOut(duration: 0.12), value: cell.type)
    }

    private var fillColor: Color {
        switch cell.type {
        case .open:
            return Color(white: 0.15)
        case .wall:
            return Color(white: 0.42)
        case .start:
            return Color.green
        case .end:
            return Color.red
        case .visited:
            return Color.blue.opacity(0.45)
        case .path(let index):
            let t = Double(index % 20) / 20.0
            return Color(hue: 0.12 + t * 0.05, saturation: 0.9, brightness: 0.95)
        }
    }
}
