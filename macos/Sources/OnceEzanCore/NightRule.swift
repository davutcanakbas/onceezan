/// When the night prayer (isha) begins.
enum NightRule: Sendable, Equatable {
    /// When the sun is this many degrees below the horizon.
    case angle(Double)
    /// A fixed number of minutes after the sunset prayer.
    case minutesAfterMaghrib(Double)
}
