import Foundation

/// Read-only view of the container. Factories get a `Resolver`, never the container, so they can't
/// change registrations halfway through building the graph.
protocol Resolver: AnyObject {
    func resolve<Service>(_ type: Service.Type, name: String?) throws -> Service
}

extension Resolver {
    /// Resolves a service, inferring its type from context: `let service: any PurchaseService = try resolver.resolve()`.
    func resolve<Service>(_ type: Service.Type = Service.self) throws -> Service {
        try resolve(type, name: nil)
    }

    /// Resolves a dependency the app can't run without, at the composition root only.
    ///
    /// A failure here is a wiring bug, not a runtime condition. `CompositionRootTests` resolves the whole
    /// graph, so the bug fails CI long before it can stop the app.
    func require<Service>(_ type: Service.Type = Service.self, name: String? = nil) -> Service {
        do {
            return try resolve(type, name: name)
        } catch {
            preconditionFailure("Dependency graph is misconfigured: \(error)")
        }
    }
}

/// Registers one area's dependencies. The composition root runs assemblies in order.
protocol Assembly {
    func assemble(into container: DependencyContainer)
}

nonisolated enum DependencyError: Error, Equatable, CustomStringConvertible {
    case notRegistered(service: String)
    case circularDependency(chain: [String])
    case typeMismatch(service: String, produced: String)

    var description: String {
        switch self {
        case let .notRegistered(service):
            "No registration for \(service)."
        case let .circularDependency(chain):
            "Circular dependency: \(chain.joined(separator: " → "))."
        case let .typeMismatch(service, produced):
            "Factory for \(service) produced \(produced)."
        }
    }
}
