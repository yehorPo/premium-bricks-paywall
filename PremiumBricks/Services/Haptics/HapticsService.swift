import UIKit

nonisolated enum HapticFeedback: Equatable {
    case selection
    case success
    case warning
    case error
}

/// Haptics behind a protocol: view models stay UIKit-free and tests can assert on feedback.
protocol HapticsService: AnyObject {
    func play(_ feedback: HapticFeedback)
}

final class SystemHapticsService: HapticsService {
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()

    func play(_ feedback: HapticFeedback) {
        switch feedback {
        case .selection:
            selectionGenerator.selectionChanged()
        case .success:
            notificationGenerator.notificationOccurred(.success)
        case .warning:
            notificationGenerator.notificationOccurred(.warning)
        case .error:
            notificationGenerator.notificationOccurred(.error)
        }
    }
}
