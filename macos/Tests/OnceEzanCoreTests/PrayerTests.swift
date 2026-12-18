import Foundation
import Testing
@testable import OnceEzanCore

/// The same cities, days and expected minutes as `tests/test_prayer.py` in the Windows app.
struct PrayerTests {
    @Test(arguments: [
        (41.0082, 28.9784, CivilDay(year: 2026, month: 12, day: 17), ["06:44", "13:05", "15:24", "17:44", "19:11"]),
        (41.0082, 28.9784, CivilDay(year: 2026, month: 12, day: 16), ["06:43", "13:05", "15:23", "17:44", "19:11"]),
        (41.0082, 28.9784, CivilDay(year: 2026, month: 6, day: 21), ["03:24", "13:11", "17:11", "20:47", "22:38"]),
        (38.5010, 43.3730, CivilDay(year: 2026, month: 12, day: 17), ["05:42", "12:08", "14:33", "16:54", "18:17"]),
        (36.8969, 30.7133, CivilDay(year: 2026, month: 6, day: 21), ["03:46", "13:04", "16:55", "20:27", "22:05"]),
        (39.9334, 32.8597, CivilDay(year: 2026, month: 12, day: 17), ["06:27", "12:50", "15:11", "17:32", "18:57"]),
    ])
    func matchesDiyanetMethod(latitude: Double, longitude: Double, day: CivilDay, expected: [String]) {
        let times = PrayerCalculator.times(latitude: latitude, longitude: longitude, day: day, timeZoneHours: 3)
        #expect(Prayer.allCases.map { times[$0.rawValue] } == expected)
    }

    @Test func turkeyIsThreeHoursAheadAllYear() {
        #expect(PlaceTime.turkey.offsetHours(on: CivilDay(year: 2026, month: 1, day: 15)) == 3)
        #expect(PlaceTime.turkey.offsetHours(on: CivilDay(year: 2026, month: 7, day: 15)) == 3)
    }

    @Test func otherPlacesFollowTheirOwnSummerTime() {
        let berlin = PlaceTime(identifier: "Europe/Berlin")
        #expect(berlin.offsetHours(on: CivilDay(year: 2026, month: 1, day: 15)) == 1)
        #expect(berlin.offsetHours(on: CivilDay(year: 2026, month: 7, day: 15)) == 2)
        #expect(PlaceTime(identifier: "Asia/Riyadh").offsetHours(on: CivilDay(year: 2026, month: 7, day: 15)) == 3)
        #expect(PlaceTime(identifier: "Asia/Tehran").offsetHours(on: CivilDay(year: 2026, month: 7, day: 15)) == 3.5)
    }

    func place(latitude: Double = 41.0082, longitude: Double = 28.9784, zone: String = Place.turkeyZone) -> Place {
        Place(name: "İstanbul", countryCode: "TR", latitude: latitude, longitude: longitude, timeZoneID: zone)
    }

    @Test func refusesCoordinatesOutsideEarthOddYearsAndUnknownZones() {
        let diyanet = MethodCatalog.diyanet
        #expect(AladhanClient.monthURL(year: 2026, month: 12, place: place(latitude: 120), method: diyanet, school: .standard) == nil)
        #expect(AladhanClient.monthURL(year: 1990, month: 12, place: place(), method: diyanet, school: .standard) == nil)
        #expect(AladhanClient.monthURL(year: 2026, month: 12, place: place(zone: "Nowhere/None"), method: diyanet, school: .standard) == nil)
    }

    @Test func theRequestNamesTheMethodSchoolRuleAndZone() throws {
        let url = try #require(
            AladhanClient.monthURL(year: 2026, month: 12, place: place(), method: MethodCatalog.diyanet, school: .standard)
        )
        #expect(
            url.absoluteString
                == "https://api.aladhan.com/v1/calendar/2026/12?latitude=41.0082&longitude=28.9784"
                + "&method=13&school=0&latitudeAdjustmentMethod=3&timezonestring=Europe/Istanbul"
        )
        let berlin = Place(name: "Berlin", countryCode: "DE", latitude: 52.52, longitude: 13.405, timeZoneID: "Europe/Berlin")
        let other = try #require(
            AladhanClient.monthURL(year: 2027, month: 1, place: berlin, method: MethodCatalog.muslimWorldLeague, school: .hanafi)
        )
        #expect(other.absoluteString.contains("method=3&school=1"))
        #expect(other.absoluteString.hasSuffix("timezonestring=Europe/Berlin"))
        #expect(AladhanClient.isTrusted(other))
    }

    @Test func aSingleDayIsAskedWithTheDayFirst() throws {
        let url = try #require(
            AladhanClient.dayURL(
                CivilDay(year: 2026, month: 12, day: 7), place: place(), method: MethodCatalog.diyanet, school: .standard
            )
        )
        #expect(
            url.absoluteString
                == "https://api.aladhan.com/v1/timings/07-12-2026?latitude=41.0082&longitude=28.9784"
                + "&method=13&school=0&latitudeAdjustmentMethod=3&timezonestring=Europe/Istanbul"
        )
        #expect(AladhanClient.isTrusted(url))
    }

    @Test func aSingleDayAnswerIsReadLikeAMonthWithOneDay() {
        let payload: [String: Any] = [
            "data": [
                "timings": [
                    "Fajr": "06:44", "Dhuhr": "13:05", "Asr": "15:24", "Maghrib": "17:44", "Isha": "19:11",
                ],
                "date": ["gregorian": ["date": "17-12-2026"]],
            ]
        ]
        #expect(
            AladhanCalendar.days(in: payload) == [
                "2026-12-17": ["fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"]
            ]
        )
    }

    @Test func onlyTheAladhanHostOverHTTPSIsTrusted() {
        #expect(AladhanClient.isTrusted(URL(string: "https://api.aladhan.com/v1/calendar/2026/12")))
        #expect(!AladhanClient.isTrusted(URL(string: "http://api.aladhan.com/v1/calendar/2026/12")))
        #expect(!AladhanClient.isTrusted(URL(string: "https://example.com/v1/calendar/2026/12")))
        #expect(!AladhanClient.isTrusted(nil))
    }

    @Test func calendarParsingStripsTheTimeZoneSuffix() {
        let payload: [String: Any] = [
            "data": [
                [
                    "timings": [
                        "Fajr": "06:44 (TRT)", "Dhuhr": "13:05", "Asr": "15:24", "Maghrib": "17:44", "Isha": "19:11",
                    ],
                    "date": ["gregorian": ["date": "17-12-2026"]],
                ]
            ]
        ]
        #expect(
            AladhanCalendar.days(in: payload) == [
                "2026-12-17": ["fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"]
            ]
        )
    }

    @Test func aDayWithAMissingTimeIsLeftOut() {
        let payload: [String: Any] = [
            "data": [["timings": ["Fajr": "06:44", "Dhuhr": "13:05"], "date": ["gregorian": ["date": "17-12-2026"]]]]
        ]
        #expect(AladhanCalendar.days(in: payload).isEmpty)
    }

    @Test func decodingNeedsTheSuccessCode() {
        let failed = Data(#"{"code": 500, "data": []}"#.utf8)
        #expect(AladhanCalendar.decode(failed) == nil)
        #expect(AladhanCalendar.decode(Data("not json".utf8)) == nil)
    }
}
