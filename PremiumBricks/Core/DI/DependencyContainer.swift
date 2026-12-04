import Foundation

/// How long a resolved instance lives.
enum DependencyScope {
    /// A new instance on every resolution.
    case transient
    /// One instance per container, created lazily on first resolution and then reused.
    case container
}

/// Hand-written dependency injection container. No third-party framework.
///
/// - Registrations are keyed by service type plus an optional name, so one protocol can have several
///   implementations side by side.
/// - `.container` scope caches the instance; `.transient` builds a new one every time.
/// - Resolutions are tracked on a stack, so a dependency cycle throws `DependencyError.circularDependency`
///   with the full chain instead of recursing until the stack overflows.
/// - Main-actor isolated (the module default): the graph is built once at launch, on the main thread.
final class DependencyContainer: Resolver {
    private struct Key: Hashable, CustomStringConvertible {
        let type: ObjectIdentifier
        let name: String?
        let typeName: String

        init(_ type: Any.Type, name: String?) {
            self.type = ObjectIdentifier(type)
            self.name = name
            typeName = String(describing: type)
        }

        static func == (lhs: Key, rhs: Key) -> Bool {
            lhs.type == rhs.type && lhs.name == rhs.name
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(type)
            hasher.combine(name)
        }

        var description: String {
            name.map { "\(typeName)(\"\($0)\")" } ?? typeName
        }
    }

    private struct Registration {
        let scope: DependencyScope
        let factory: (Resolver) throws -> Any
    }

    private var registrations: [Key: Registration] = [:]
    private var cachedInstances: [Key: Any] = [:]
    private var resolutionStack: [Key] = []

    init() {}

    /// Creates a container and lets each assembly register its part of the graph, in order.
    convenience init(assemblies: [any Assembly]) {
        self.init()
        for assembly in assemblies {
            assembly.assemble(into: self)
        }
    }

    /// Registers a factory for `type`. Registering the same type and name again replaces the earlier
    /// registration and drops its cached instance. Tests use this to swap in doubles.
    @discardableResult
    func register<Service>(
        _ type: Service.Type,
        name: String? = nil,
        scope: DependencyScope = .transient,
        factory: @escaping (Resolver) throws -> Service
    ) -> Self {
        let key = Key(type, name: name)
        registrations[key] = Registration(scope: scope, factory: factory)
        cachedInstances[key] = nil
        return self
    }

    func resolve<Service>(_ type: Service.Type, name: String?) throws -> Service {
        let key = Key(type, name: name)
        guard let registration = registrations[key] else {
            throw DependencyError.notRegistered(service: key.description)
        }
        if let cached = cachedInstances[key] {
            return try cast(cached, to: type, key: key)
        }
        guard !resolutionStack.contains(key) else {
            throw DependencyError.circularDependency(chain: (resolutionStack + [key]).map(\.description))
        }

        resolutionStack.append(key)
        defer { resolutionStack.removeLast() }

        let instance = try cast(registration.factory(self), to: type, key: key)
        if registration.scope == .container {
            cachedInstances[key] = instance
        }
        return instance
    }

    func isRegistered<Service>(_ type: Service.Type, name: String? = nil) -> Bool {
        registrations[Key(type, name: name)] != nil
    }

    private func cast<Service>(_ instance: Any, to type: Service.Type, key: Key) throws -> Service {
        guard let service = instance as? Service else {
            throw DependencyError.typeMismatch(service: key.description, produced: String(describing: Swift.type(of: instance)))
        }
        return service
    }
}
