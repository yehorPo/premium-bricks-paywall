import Testing
@testable import PremiumBricks

struct DependencyContainerTests {
    private final class Engine {}

    private final class Car {
        let engine: Engine

        init(engine: Engine) {
            self.engine = engine
        }
    }

    private protocol Greeter: AnyObject {}
    private final class EnglishGreeter: Greeter {}
    private final class UkrainianGreeter: Greeter {}

    private final class ChickenNode {}
    private final class EggNode {}

    private let container = DependencyContainer()

    @Test func transientScopeBuildsNewInstanceEveryTime() throws {
        container.register(Engine.self, scope: .transient) { _ in Engine() }

        let first: Engine = try container.resolve()
        let second: Engine = try container.resolve()

        #expect(first !== second)
    }

    @Test func containerScopeReusesInstance() throws {
        container.register(Engine.self, scope: .container) { _ in Engine() }

        let first: Engine = try container.resolve()
        let second: Engine = try container.resolve()

        #expect(first === second)
    }

    @Test func factoriesResolveTheirOwnDependencies() throws {
        container.register(Engine.self, scope: .container) { _ in Engine() }
        container.register(Car.self) { resolver in Car(engine: try resolver.resolve()) }

        let car: Car = try container.resolve()
        let engine: Engine = try container.resolve()

        #expect(car.engine === engine)
    }

    @Test func namedRegistrationsLiveSideBySide() throws {
        container.register((any Greeter).self, name: "en", scope: .container) { _ in EnglishGreeter() }
        container.register((any Greeter).self, name: "uk", scope: .container) { _ in UkrainianGreeter() }

        #expect(try container.resolve((any Greeter).self, name: "en") is EnglishGreeter)
        #expect(try container.resolve((any Greeter).self, name: "uk") is UkrainianGreeter)
        #expect(!container.isRegistered((any Greeter).self))
    }

    @Test func missingRegistrationThrowsWithServiceName() {
        #expect(throws: DependencyError.notRegistered(service: "Engine")) {
            let _: Engine = try container.resolve()
        }
    }

    @Test func circularDependencyThrowsWithFullChain() {
        container.register(ChickenNode.self) { resolver in
            _ = try resolver.resolve(EggNode.self)
            return ChickenNode()
        }
        container.register(EggNode.self) { resolver in
            _ = try resolver.resolve(ChickenNode.self)
            return EggNode()
        }

        #expect(throws: DependencyError.circularDependency(chain: ["ChickenNode", "EggNode", "ChickenNode"])) {
            let _: ChickenNode = try container.resolve()
        }
    }

    @Test func reRegistrationReplacesCachedInstance() throws {
        container.register(Engine.self, scope: .container) { _ in Engine() }
        let original: Engine = try container.resolve()

        let replacement = Engine()
        container.register(Engine.self, scope: .container) { _ in replacement }

        #expect(try container.resolve(Engine.self) === replacement)
        #expect(try container.resolve(Engine.self) !== original)
    }

    @Test func failedResolutionDoesNotPoisonLaterOnes() throws {
        container.register(Car.self) { resolver in Car(engine: try resolver.resolve()) }
        #expect(throws: DependencyError.self) {
            let _: Car = try container.resolve()
        }

        container.register(Engine.self) { _ in Engine() }

        #expect(throws: Never.self) {
            let _: Car = try container.resolve()
        }
    }

    @Test func errorsDescribeTheProblem() {
        #expect(DependencyError.notRegistered(service: "Engine").description == "No registration for Engine.")
        #expect(DependencyError.circularDependency(chain: ["A", "B", "A"]).description == "Circular dependency: A → B → A.")
    }
}
