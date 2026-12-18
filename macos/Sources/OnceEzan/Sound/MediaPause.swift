import Foundation

/// What the app knows about its own play/pause key presses during one quiet window.
///
/// The key is a toggle, and the app cannot ask a player whether it is playing. So it
/// watches which programs have sound output running before and after a press, and it
/// always ends a window having pressed the key an even number of times.
nonisolated struct MediaPause: Sendable {
    enum Outcome: Sendable {
        /// The key has not been pressed.
        case idle
        /// Pressed once; waiting to see whether a program stops its sound.
        case pending
        /// A program that was playing stopped: the music is paused.
        case confirmed
        /// The press did not pause anything, so it was pressed back.
        case undone
    }

    var outcome = Outcome.idle
    var pressedAt: ContinuousClock.Instant?
    /// Programs with sound output running just before the press.
    var playingBefore: Set<pid_t> = []
    /// Programs from `playingBefore` that stopped after the press.
    var stopped: Set<pid_t> = []
}
