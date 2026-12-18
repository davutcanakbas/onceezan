import Foundation

/// What the app is doing right now, before it is put into words in the user's language.
public enum StatusLine: Equatable, Sendable {
    case starting
    case needsPlace
    case off
    case fadingDown(Prayer)
    case quiet(Prayer)
    case restoring
    /// An ezan was left alone because this app had the microphone open.
    case call(app: String)
    case next(Prayer, at: Date, isToday: Bool)
    case noneLeft

    /// True during the ezan itself, while the sound is held at zero.
    public var isQuiet: Bool {
        if case .quiet = self { true } else { false }
    }
}
