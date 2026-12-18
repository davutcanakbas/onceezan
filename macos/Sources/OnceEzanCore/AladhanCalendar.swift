import Foundation

/// One day's five prayer times, keyed by `Prayer.rawValue`, as "HH:mm" text.
public typealias DayTimes = [String: String]

/// A month of days, keyed by ISO day ("2026-12-17").
public typealias MonthTimes = [String: DayTimes]

/// Turns the Aladhan answer for a month, or for a single day, into day → times.
public enum AladhanCalendar {
    private static let sourceNames: [(Prayer, String)] = [
        (.fajr, "Fajr"), (.dhuhr, "Dhuhr"), (.asr, "Asr"), (.maghrib, "Maghrib"), (.isha, "Isha"),
    ]

    /// Decodes a full answer. Returns nil unless the service reported success and gave at least one day.
    public static func decode(_ data: Data) -> MonthTimes? {
        guard let payload = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let code = payload["code"]
        guard (code as? Int) == 200 || (code as? String) == "200" else { return nil }
        let days = days(in: payload)
        return days.isEmpty ? nil : days
    }

    /// Reads `data`: a list of days for a month, one day for a single date.
    /// Days with a missing or odd time are left out.
    static func days(in payload: [String: Any]) -> MonthTimes {
        var days: MonthTimes = [:]
        let items = payload["data"] as? [Any] ?? (payload["data"] as? [String: Any]).map { [$0] } ?? []
        for case let item as [String: Any] in items {
            let date = item["date"] as? [String: Any]
            let gregorian = (date?["gregorian"] as? [String: Any])?["date"] as? String ?? ""
            // The service writes the day first: "17-12-2026".
            let parts = gregorian.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3 else { continue }
            let day = CivilDay(year: parts[2], month: parts[1], day: parts[0])

            let timings = item["timings"] as? [String: Any] ?? [:]
            var parsed: DayTimes = [:]
            for (prayer, name) in sourceNames {
                guard let raw = timings[name] as? String else { continue }
                // "06:44 (TRT)" → "06:44"
                let clock = String(raw.split(separator: " ").first?.prefix(5) ?? "")
                if clock.count == 5, ClockTime(clock) != nil {
                    parsed[prayer.rawValue] = clock
                }
            }
            if parsed.count == Prayer.allCases.count {
                days[day.iso] = parsed
            }
        }
        return days
    }
}
