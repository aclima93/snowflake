import KotlinCoroutineSupport
import Observation

// Lets SwiftUI follow the state of a Kotlin view model
@MainActor
@Observable
final class FlowState<Value> {
    private(set) var value: Value
    @ObservationIgnored private var task: Task<Void, Error>?

    init(_ flow: any KotlinTypedStateFlow<Value>) {
        value = flow.value
        task = Task { [weak self] in
            for try await value in flow.asAsyncSequence() {
                self?.value = value
            }
        }
    }

    deinit {
        task?.cancel()
    }
}
