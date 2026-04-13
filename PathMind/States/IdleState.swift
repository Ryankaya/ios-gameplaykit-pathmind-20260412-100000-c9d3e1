import Foundation
import GameplayKit

final class IdleState: GKState {
    override func isValidNextState(_ stateClass: AnyClass) -> Bool {
        stateClass == SearchingState.self
    }
}
