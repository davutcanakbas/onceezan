/// When the sunset prayer (maghrib) begins.
enum SunsetRule: Sendable, Equatable {
    /// At sunset.
    case sunset
    /// When the sun is this many degrees below the horizon.
    case angle(Double)
    /// A fixed number of minutes after sunset.
    case minutesAfterSunset(Double)
}
