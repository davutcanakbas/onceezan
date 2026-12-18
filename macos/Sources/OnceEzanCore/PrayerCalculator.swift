import Foundation

/// Prayer times worked out on this Mac, for when the service cannot be reached.
///
/// The solar part is a line-for-line port of `prayer.py` in the Windows app (the
/// PrayTimes method). What changes from one authority to the next — the twilight
/// angles, fixed minutes and small corrections — comes from `PrayerMethod`.
/// Checked against the service: fajr, dhuhr, maghrib and isha agree to the minute,
/// asr can differ by one minute.
public enum PrayerCalculator {
    /// Local clock text ("HH:mm") for the five prayers. "--:--" where the sun gives no answer.
    ///
    /// - Parameter timeZoneHours: hours ahead of UTC at the place on that day.
    public static func times(
        latitude: Double,
        longitude: Double,
        day: CivilDay,
        timeZoneHours: Double,
        method: PrayerMethod = MethodCatalog.diyanet,
        school: AsrSchool = .standard
    ) -> DayTimes {
        let julian = julianDay(day) - longitude / (15.0 * 24.0)
        let maghribAngle: Double = if case .angle(let angle) = method.maghrib { angle } else { 0.0 }
        let ishaAngle: Double = if case .angle(let angle) = method.isha { angle } else { 18.0 }

        var times = SolarTimes(
            fajr: sunAngleTime(method.fajrAngle, 5.0 / 24.0, before: true, latitude, julian),
            sunrise: sunAngleTime(0.833, 6.0 / 24.0, before: true, latitude, julian),
            dhuhr: midday(julian, 12.0 / 24.0),
            asr: asrTime(school.shadowFactor, 13.0 / 24.0, latitude, julian),
            sunset: sunAngleTime(0.833, 18.0 / 24.0, before: false, latitude, julian),
            maghrib: sunAngleTime(maghribAngle, 18.0 / 24.0, before: false, latitude, julian),
            isha: sunAngleTime(ishaAngle, 18.0 / 24.0, before: false, latitude, julian)
        )
        times.shiftAll(by: timeZoneHours - longitude / 15.0)
        adjustHighLatitudes(&times, method)

        switch method.maghrib {
        case .sunset: times.maghrib = times.sunset
        case .minutesAfterSunset(let minutes): times.maghrib = times.sunset + minutes / 60.0
        case .angle: break
        }
        if case .minutesAfterMaghrib(let minutes) = method.isha {
            let wait = method.longerIshaInRamadan && day.isRamadan ? 120.0 : minutes
            times.isha = times.maghrib + wait / 60.0
        }

        func text(_ prayer: Prayer, _ hours: Double) -> String {
            clockText(hours + (method.offsets[prayer] ?? 0.0) / 60.0)
        }
        return [
            Prayer.fajr.rawValue: text(.fajr, times.fajr),
            Prayer.dhuhr.rawValue: text(.dhuhr, times.dhuhr),
            Prayer.asr.rawValue: text(.asr, times.asr),
            Prayer.maghrib.rawValue: text(.maghrib, times.maghrib),
            Prayer.isha.rawValue: text(.isha, times.isha),
        ]
    }

    // MARK: - Solar maths

    private static func sunAngleTime(
        _ angle: Double, _ moment: Double, before: Bool, _ latitude: Double, _ julian: Double
    ) -> Double {
        let declination = sunPosition(julian + moment).declination
        let noon = midday(julian, moment)
        let cosine = (-sin(angle) - sin(declination) * sin(latitude)) / (cos(declination) * cos(latitude))
        // Outside -1...1 the sun never reaches this angle; acos then gives "not a number".
        let hours = arccos(cosine) / 15.0
        return noon + (before ? -hours : hours)
    }

    private static func asrTime(
        _ shadowFactor: Double, _ moment: Double, _ latitude: Double, _ julian: Double
    ) -> Double {
        let declination = sunPosition(julian + moment).declination
        let angle = -arccot(shadowFactor + tan(abs(latitude - declination)))
        return sunAngleTime(angle, moment, before: false, latitude, julian)
    }

    /// Far north in summer the sky never gets dark enough for the twilight angles. The night is
    /// then shared out by angle (the service's "angle based" rule), so fajr and isha still exist.
    private static func adjustHighLatitudes(_ times: inout SolarTimes, _ method: PrayerMethod) {
        let night = fixHour(times.sunrise - times.sunset)

        func pull(_ value: Double, toward base: Double, angle: Double, before: Bool) -> Double {
            let portion = night * angle / 60.0
            let gap = before ? fixHour(base - value) : fixHour(value - base)
            if value.isNaN || gap > portion {
                return base + (before ? -portion : portion)
            }
            return value
        }

        times.fajr = pull(times.fajr, toward: times.sunrise, angle: method.fajrAngle, before: true)
        if case .angle(let angle) = method.isha {
            times.isha = pull(times.isha, toward: times.sunset, angle: angle, before: false)
        }
        if case .angle(let angle) = method.maghrib {
            times.maghrib = pull(times.maghrib, toward: times.sunset, angle: angle, before: false)
        }
    }

    private static func sunPosition(_ julian: Double) -> (declination: Double, equation: Double) {
        let days = julian - 2451545.0
        let anomaly = fixAngle(357.529 + 0.98560028 * days)
        let meanLongitude = fixAngle(280.459 + 0.98564736 * days)
        let ecliptic = fixAngle(meanLongitude + 1.915 * sin(anomaly) + 0.020 * sin(2 * anomaly))
        let obliquity = 23.439 - 0.00000036 * days
        let rightAscension = arctan2(cos(obliquity) * sin(ecliptic), cos(ecliptic)) / 15.0
        let equation = meanLongitude / 15.0 - fixHour(rightAscension)
        let declination = arcsin(sin(obliquity) * sin(ecliptic))
        return (declination, equation)
    }

    private static func midday(_ julian: Double, _ moment: Double) -> Double {
        fixHour(12.0 - sunPosition(julian + moment).equation)
    }

    private static func julianDay(_ day: CivilDay) -> Double {
        var year = Double(day.year)
        var month = Double(day.month)
        if day.month <= 2 {
            year -= 1
            month += 12
        }
        let century = (year / 100).rounded(.down)
        let gregorian = 2 - century + (century / 4).rounded(.down)
        return (365.25 * (year + 4716)).rounded(.down)
            + (30.6001 * (month + 1)).rounded(.down)
            + Double(day.day)
            + gregorian
            - 1524.5
    }

    private static func clockText(_ value: Double) -> String {
        if value.isNaN { return "--:--" }
        let rounded = fixHour(value + 0.5 / 60.0)
        let hours = rounded.rounded(.down)
        let minutes = ((rounded - hours) * 60.0).rounded(.down)
        return "\(Digits.pad(Int(hours) % 24, 2)):\(Digits.pad(Int(minutes), 2))"
    }

    // MARK: - Degrees

    private static func fixAngle(_ angle: Double) -> Double { fix(angle, 360.0) }

    private static func fixHour(_ hour: Double) -> Double { fix(hour, 24.0) }

    private static func fix(_ value: Double, _ span: Double) -> Double {
        if value.isNaN { return value }
        let wrapped = value - span * (value / span).rounded(.down)
        return wrapped < 0 ? wrapped + span : wrapped
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180.0 }

    private static func degrees(_ radians: Double) -> Double { radians * 180.0 / .pi }

    private static func sin(_ value: Double) -> Double { Foundation.sin(radians(value)) }

    private static func cos(_ value: Double) -> Double { Foundation.cos(radians(value)) }

    private static func tan(_ value: Double) -> Double { Foundation.tan(radians(value)) }

    private static func arcsin(_ value: Double) -> Double { degrees(Foundation.asin(value)) }

    private static func arccos(_ value: Double) -> Double { degrees(Foundation.acos(value)) }

    private static func arctan2(_ y: Double, _ x: Double) -> Double { degrees(Foundation.atan2(y, x)) }

    private static func arccot(_ value: Double) -> Double { degrees(Foundation.atan(1.0 / value)) }
}
