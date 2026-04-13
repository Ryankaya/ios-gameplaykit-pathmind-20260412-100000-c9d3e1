import Foundation
import GameplayKit

final class NoPathState: GKState {
    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == IdleState.self
    }
}
