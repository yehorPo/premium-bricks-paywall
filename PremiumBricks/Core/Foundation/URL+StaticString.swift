import Foundation

extension URL {
    /// Creates a URL from a compile-time literal. An invalid literal is a programmer error, so it traps.
    nonisolated init(staticString: StaticString) {
        guard let url = URL(string: "\(staticString)") else {
            preconditionFailure("Invalid URL literal: \(staticString)")
        }
        self = url
    }
}
