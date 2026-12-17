import Foundation

/// Downloads prayer times for a place, by the chosen method: a month at a time,
/// or single days when the service's month list is out of order.
public enum AladhanClient {
    static let host = "api.aladhan.com"
    private static let maximumBytes = 1_048_576
    private static let session = URLSession(configuration: .ephemeral)

    /// The address for one month, or nil when the date or the coordinates make no sense.
    public static func monthURL(
        year: Int, month: Int, place: Place, method: PrayerMethod, school: AsrSchool
    ) -> URL? {
        guard (2000...2100).contains(year), (1...12).contains(month), place.isValid,
              TimeZone(identifier: place.timeZoneID) != nil
        else { return nil }
        return url(path: "/v1/calendar/\(year)/\(month)", place: place, method: method, school: school)
    }

    /// The address for one day. The service writes the day first: "17-12-2026".
    public static func dayURL(_ day: CivilDay, place: Place, method: PrayerMethod, school: AsrSchool) -> URL? {
        guard (2000...2100).contains(day.year), place.isValid, TimeZone(identifier: place.timeZoneID) != nil
        else { return nil }
        let date = "\(Digits.pad(day.day, 2))-\(Digits.pad(day.month, 2))-\(day.year)"
        return url(path: "/v1/timings/\(date)", place: place, method: method, school: school)
    }

    private static func url(path: String, place: Place, method: PrayerMethod, school: AsrSchool) -> URL? {
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = host
        parts.path = path
        parts.queryItems = [
            URLQueryItem(name: "latitude", value: fiveDecimals(place.latitude)),
            URLQueryItem(name: "longitude", value: fiveDecimals(place.longitude)),
            URLQueryItem(name: "method", value: String(method.id)),
            URLQueryItem(name: "school", value: String(school.rawValue)),
            // The far-north rule the calculation on this Mac uses too.
            URLQueryItem(name: "latitudeAdjustmentMethod", value: "3"),
            URLQueryItem(name: "timezonestring", value: place.timeZoneID),
        ]
        return parts.url
    }

    /// One month of days, or nil when offline or when the answer is not usable.
    public static func fetchMonth(
        year: Int, month: Int, place: Place, method: PrayerMethod, school: AsrSchool
    ) async -> MonthTimes? {
        await fetch(monthURL(year: year, month: month, place: place, method: method, school: school))
    }

    /// One day, in the same form as a month with a single day in it.
    public static func fetchDay(
        _ day: CivilDay, place: Place, method: PrayerMethod, school: AsrSchool
    ) async -> MonthTimes? {
        await fetch(dayURL(day, place: place, method: method, school: school))
    }

    private static func fetch(_ url: URL?) async -> MonthTimes? {
        guard let url else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 12)
        request.setValue("OnceEzan/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        do {
            let (data, response) = try await session.data(for: request, delegate: AladhanHostPin())
            guard let http = response as? HTTPURLResponse, http.statusCode == 200,
                  isTrusted(response.url), data.count <= maximumBytes
            else { return nil }
            return AladhanCalendar.decode(data)
        } catch {
            return nil
        }
    }

    static func isTrusted(_ url: URL?) -> Bool {
        url?.scheme == "https" && url?.host()?.lowercased() == host
    }

    /// Plain digits with a dot, whatever the Mac's language is.
    private static func fiveDecimals(_ value: Double) -> String {
        String((value * 100_000).rounded() / 100_000)
    }
}
