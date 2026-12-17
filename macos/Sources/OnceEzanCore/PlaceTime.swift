import Foundation

/// The clock of one place.
///
/// Prayer times are wall-clock times of the chosen place, so the app reads them through
/// this and works even when the Mac itself is set to another time zone.
public struct PlaceTime: Sendable, Equatable {
    public let zone: TimeZone
    public let calendar: Calendar

    public init(zone: TimeZone) {
        self.zone = zone
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        self.calendar = calendar
    }

    /// An unknown zone name falls back to the Mac's own zone.
    public init(identifier: String) {
        self.init(zone: TimeZone(identifier: identifier) ?? .current)
    }

    public static let turkey = PlaceTime(identifier: Place.turkeyZone)

    /// The day, at this place, that contains a moment.
    public func day(of date: Date) -> CivilDay {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return CivilDay(year: parts.year ?? 2000, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// The moment a clock time happens at this place on a day.
    public func date(_ day: CivilDay, hour: Int, minute: Int, second: Int = 0) -> Date? {
        let parts = DateComponents(
            year: day.year, month: day.month, day: day.day, hour: hour, minute: minute, second: second
        )
        return calendar.date(from: parts)
    }

    /// Hours ahead of UTC at noon of a day. Summer time makes this change during the year.
    public func offsetHours(on day: CivilDay) -> Double {
        guard let noon = date(day, hour: 12, minute: 0) else { return 0 }
        return Double(zone.secondsFromGMT(for: noon)) / 3600
    }

    /// "13:05", or "13:05:30" with seconds.
    public func clock(_ date: Date, seconds: Bool = false) -> String {
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        let text = "\(Digits.pad(parts.hour ?? 0, 2)):\(Digits.pad(parts.minute ?? 0, 2))"
        return seconds ? "\(text):\(Digits.pad(parts.second ?? 0, 2))" : text
    }

    /// True when a clock here shows a different time than the Mac's own clock at that moment.
    public func differsFromMac(at date: Date) -> Bool {
        zone.secondsFromGMT(for: date) != TimeZone.current.secondsFromGMT(for: date)
    }
}
