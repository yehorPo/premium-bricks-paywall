import Foundation

/// Abstracts `Task.sleep`, so stubbed latency can be skipped or held open in tests.
protocol TaskSleeping {
    func sleep(for duration: Duration) async throws
}

struct TaskSleeper: TaskSleeping {
    func sleep(for duration: Duration) async throws {
        guard duration > .zero else { return }
        try await Task.sleep(for: duration)
    }
}
