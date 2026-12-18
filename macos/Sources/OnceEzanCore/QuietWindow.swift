import Foundation

/// The stretch of time around one ezan: sound down, silence, sound back up.
public struct QuietWindow: Hashable, Sendable {
    public let prayer: Prayer
    public let day: CivilDay
    public var fadeStart: Date
    public var quietStart: Date
    public var quietEnd: Date
    public var fadeEnd: Date
    /// Names this one ezan, e.g. "2026-12-17:dhuhr". Used to skip it.
    public let key: String

    public init(
        prayer: Prayer, day: CivilDay,
        fadeStart: Date, quietStart: Date, quietEnd: Date, fadeEnd: Date,
        key: String? = nil
    ) {
        self.prayer = prayer
        self.day = day
        self.fadeStart = fadeStart
        self.quietStart = quietStart
        self.quietEnd = quietEnd
        self.fadeEnd = fadeEnd
        self.key = key ?? Self.key(day: day, prayer: prayer)
    }

    public static func key(day: CivilDay, prayer: Prayer) -> String {
        "\(day.iso):\(prayer.rawValue)"
    }

    public func phase(at moment: Date) -> QuietPhase? {
        if fadeStart <= moment, moment < quietStart { return .down }
        if quietStart <= moment, moment < quietEnd { return .quiet }
        if quietEnd <= moment, moment < fadeEnd { return .up }
        return nil
    }
}
