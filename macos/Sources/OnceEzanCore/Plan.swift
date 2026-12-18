/// What the scheduler should act on right now.
public struct Plan: Sendable {
    public let enabled: Bool
    public let located: Bool
    public let windows: [QuietWindow]
    /// The clock of the chosen place; the Mac's own clock while no place is chosen.
    public let time: PlaceTime

    public init(enabled: Bool, located: Bool, windows: [QuietWindow], time: PlaceTime) {
        self.enabled = enabled
        self.located = located
        self.windows = windows
        self.time = time
    }
}
