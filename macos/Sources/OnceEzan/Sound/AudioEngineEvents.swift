/// What the audio engine tells the rest of the app, so it can be saved to disk.
nonisolated struct AudioEngineEvents: Sendable {
    /// The user's own volume changed (0...1).
    let rememberVolume: @Sendable (Double) -> Void
    /// The app started or stopped holding the sound down.
    let holdingChanged: @Sendable (Bool) -> Void
}
