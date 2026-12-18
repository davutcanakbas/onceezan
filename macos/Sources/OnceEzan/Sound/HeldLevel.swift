/// What one output was set to before the app turned it down, so it can be put back.
nonisolated struct HeldLevel: Sendable {
    /// The volume to return to. Nil when the output has no volume control.
    let volume: Float?
    /// The user had muted this output. The app then leaves it alone.
    let wasMuted: Bool
    let canMute: Bool
}
