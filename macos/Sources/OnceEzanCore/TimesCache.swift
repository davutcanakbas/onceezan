import Foundation

/// Downloaded months of prayer times for one place and one method, kept on disk between launches.
public struct TimesCache: Codable, Equatable, Sendable {
    public var lat: Double?
    public var lon: Double?
    /// Names the method, asr school and time zone the months were asked with.
    public var variant: String?
    public var months: [String: MonthTimes] = [:]

    private static let maximumBytes = 2_000_000
    private static let monthsKept = 3

    public init() {}

    /// What tells one way of asking from another: "13-0-Europe/Istanbul".
    public static func variant(method: PrayerMethod, school: AsrSchool, zoneID: String) -> String {
        "\(method.id)-\(school.rawValue)-\(zoneID)"
    }

    /// The downloaded times of one day, or nil when this place, method or day is not in the cache.
    public func day(_ day: CivilDay, latitude: Double, longitude: Double, variant: String) -> DayTimes? {
        guard isSame(latitude: latitude, longitude: longitude, variant: variant),
              let times = months[day.monthKey]?[day.iso],
              Prayer.allCases.allSatisfy({ times[$0.rawValue] != nil })
        else { return nil }
        return times
    }

    public func hasMonth(_ monthKey: String, latitude: Double, longitude: Double, variant: String) -> Bool {
        isSame(latitude: latitude, longitude: longitude, variant: variant) && (months[monthKey]?.count ?? 0) >= 28
    }

    public func isSame(latitude: Double, longitude: Double, variant: String) -> Bool {
        guard let lat, let lon, self.variant == variant else { return false }
        return abs(lat - latitude) < 0.02 && abs(lon - longitude) < 0.02
    }

    /// Stores a month. A different place or method throws the old months away.
    public mutating func store(
        _ days: MonthTimes, monthKey: String, latitude: Double, longitude: Double, variant: String
    ) {
        if !isSame(latitude: latitude, longitude: longitude, variant: variant) {
            lat = (latitude * 100_000).rounded() / 100_000
            lon = (longitude * 100_000).rounded() / 100_000
            self.variant = variant
            months = [:]
        }
        months[monthKey] = days
        // Month keys sort by date, so the newest are last.
        for stale in months.keys.sorted().dropLast(Self.monthsKept) {
            months[stale] = nil
        }
    }

    /// Adds single days to their months, keeping the days already there.
    public mutating func storeDays(_ days: MonthTimes, latitude: Double, longitude: Double, variant: String) {
        for (iso, times) in days {
            guard let day = CivilDay(iso: iso) else { continue }
            var month = isSame(latitude: latitude, longitude: longitude, variant: variant)
                ? months[day.monthKey] ?? [:] : [:]
            month[iso] = times
            store(month, monthKey: day.monthKey, latitude: latitude, longitude: longitude, variant: variant)
        }
    }

    /// Reads the cache file. A missing, oversized or damaged file gives an empty cache.
    public static func load(from url: URL) -> TimesCache {
        guard let data = try? Data(contentsOf: url), data.count < maximumBytes,
              let cache = try? JSONDecoder().decode(TimesCache.self, from: data)
        else { return TimesCache() }
        return cache
    }

    public func save(to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(self).write(to: url, options: .atomic)
    }
}
