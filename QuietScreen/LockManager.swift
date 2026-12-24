import Foundation
import LocalAuthentication

final class LockManager {
    static let shared = LockManager()
    private init() {}

    func unlock(completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            completion(false)
            return
        }
        context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Confirm it's you to exit the private screen"
        ) { success, _ in
            DispatchQueue.main.async { completion(success) }
        }
    }
}
