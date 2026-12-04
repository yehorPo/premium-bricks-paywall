import Foundation

/// What a screen wants to show above its content.
///
/// Features describe overlays as plain values built from their state. `View.dsOverlay(_:onAction:onToastDismiss:)`
/// owns rendering, transitions, Liquid Glass and accessibility. `ActionID` is the feature's own action type,
/// so button taps come back as typed values instead of closures, which keeps the state `Equatable`.
public enum DSOverlay<ActionID: Hashable>: Equatable {
    /// Blocking activity indicator.
    case progress(DSProgressContent)
    /// Blocking result card with one or two actions.
    case popup(DSPopupContent<ActionID>)
    /// Non-blocking message that dismisses itself.
    case toast(DSToastContent)

    /// Blocking overlays dim the screen, swallow touches, and hide the content below from VoiceOver.
    public var isBlocking: Bool {
        switch self {
        case .progress, .popup: true
        case .toast: false
        }
    }
}

public struct DSProgressContent: Equatable {
    public let title: String

    public init(title: String) {
        self.title = title
    }
}

public struct DSPopupAction<ActionID: Hashable>: Equatable {
    public let title: String
    public let id: ActionID

    public init(_ title: String, id: ActionID) {
        self.title = title
        self.id = id
    }
}

public struct DSPopupContent<ActionID: Hashable>: Equatable, Identifiable {
    /// Identity of the popup. A new id plays a transition even when the popup stays on screen.
    public let id: String
    public let symbol: DSSymbol
    public let tone: DSTone
    public let title: String
    public let message: String
    public let primaryAction: DSPopupAction<ActionID>
    public let secondaryAction: DSPopupAction<ActionID>?
    /// Fired by the VoiceOver escape gesture (two-finger scrub).
    public let escapeAction: ActionID?

    /// - Parameter escapeAction: defaults to the secondary action, which is conventionally the "cancel" one.
    public init(
        id: String,
        symbol: DSSymbol,
        tone: DSTone,
        title: String,
        message: String,
        primaryAction: DSPopupAction<ActionID>,
        secondaryAction: DSPopupAction<ActionID>? = nil,
        escapeAction: ActionID? = nil
    ) {
        self.id = id
        self.symbol = symbol
        self.tone = tone
        self.title = title
        self.message = message
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
        self.escapeAction = escapeAction ?? secondaryAction?.id
    }
}

public struct DSToastContent: Equatable, Identifiable {
    public let id: String
    public let symbol: DSSymbol
    public let tone: DSTone
    public let message: String
    /// Seconds on screen. Doubled while VoiceOver is running.
    public let duration: TimeInterval

    public init(id: String, symbol: DSSymbol, tone: DSTone, message: String, duration: TimeInterval = 2.5) {
        self.id = id
        self.symbol = symbol
        self.tone = tone
        self.message = message
        self.duration = duration
    }
}
