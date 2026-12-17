import Foundation

/// One calendar day, with no time zone of its own. `PlaceTime` says which moments it covers at a place.
public struct CivilDay: Hashable, Comparable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    private static let plainCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Reads "2026-12-17".
    public init?(iso: String) {
        let parts = iso.split(separator: "-")
        guard parts.count == 3, let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]) else {
            return nil
        }
        self.init(year: year, month: month, day: day)
    }

    /// "2026-12-17"
    public var iso: String {
        "\(monthKey)-\(Digits.pad(day, 2))"
    }

    /// "2026-12"
    public var monthKey: String {
        "\(Digits.pad(year, 4))-\(Digits.pad(month, 2))"
    }

    public func adding(days: Int) -> CivilDay {
        let calendar = Self.plainCalendar
        guard let noon = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)),
              let moved = calendar.date(byAdding: .day, value: days, to: noon)
        else { return self }
        let parts = calendar.dateComponents([.year, .month, .day], from: moved)
        return CivilDay(year: parts.year ?? year, month: parts.month ?? month, day: parts.day ?? day)
    }

    /// Ramadan, by the Umm al-Qura calendar. One method keeps the night prayer later in this month.
    public var isRamadan: Bool {
        var hijri = Calendar(identifier: .islamicUmmAlQura)
        hijri.timeZone = .gmt
        guard let noon = Self.plainCalendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))
        else { return false }
        return hijri.component(.month, from: noon) == 9
    }

    public static func < (lhs: CivilDay, rhs: CivilDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}
