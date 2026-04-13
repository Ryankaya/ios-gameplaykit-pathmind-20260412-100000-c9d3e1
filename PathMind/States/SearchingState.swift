import Foundation
import GameplayKit

final class SearchingState: GKState {
    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == PathFoundState.self || stateClass == NoPathState.self
    }
}
