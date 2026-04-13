import Foundation
import GameplayKit

final class PathFoundState: GKState {
    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == IdleState.self
    }
}
