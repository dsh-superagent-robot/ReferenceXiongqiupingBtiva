// Architecture: MicrokernelModules
// Layer: Data

import Foundation
import Network

@MainActor
final class NetworkLTRMonitor: ObservableObject {
    @Published private(set) var isOnlineLTR = true
    @Published private(set) var isExpensiveLTR = false

    private let monitorLTRValue = NWPathMonitor()
    private let queueLTRValue = DispatchQueue(label: "com.translator.camera.clue.network")

    init() {
        monitorLTRValue.pathUpdateHandler = { [weak self] pathLTRValue in
            Task { @MainActor in
                self?.isOnlineLTR = pathLTRValue.status == .satisfied
                self?.isExpensiveLTR = pathLTRValue.isExpensive
            }
        }
        monitorLTRValue.start(queue: queueLTRValue)
    }

    deinit {
        monitorLTRValue.cancel()
    }
}
