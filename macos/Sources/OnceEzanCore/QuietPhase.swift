/// Where we are inside one quiet window.
public enum QuietPhase: Sendable {
    /// The sound is going down, just before the ezan.
    case down
    /// The ezan: sound at zero, music paused.
    case quiet
    /// The sound is coming back.
    case up
}
