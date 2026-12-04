import Foundation
import OSLog

/// Unified-logging categories. Filter in Console.app with `subsystem:com.example.premiumbricks`.
nonisolated enum Log {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.example.premiumbricks"

    static let app = Logger(subsystem: subsystem, category: "App")
    static let navigation = Logger(subsystem: subsystem, category: "Navigation")
    static let purchases = Logger(subsystem: subsystem, category: "Purchases")
    static let analytics = Logger(subsystem: subsystem, category: "Analytics")
}
