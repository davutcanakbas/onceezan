import Foundation
import Testing
@testable import OnceEzanCore

/// The calculation on this Mac against the service's own answers: every method, at home and in
/// Berlin, in winter, at the equinox and in midsummer; Stockholm in midsummer for the far-north
/// rule; Ramadan for the methods with a fixed wait; both asr schools.
///
/// The answers were read from `api.aladhan.com/v1/timings` on 2026-12-17 with
/// `latitudeAdjustmentMethod=3`, which is what the app asks for too.
struct MethodTests {
    /// method, school, latitude, longitude, zone, day, fajr, dhuhr, asr, maghrib, isha
    static let serviceAnswers = """
        0,0,52.52,13.405,Europe/Berlin,2026-12-18,06:19,12:03,13:38,16:19,17:33
        0,0,52.52,13.405,Europe/Berlin,2027-03-21,04:25,12:14,15:30,18:42,19:49
        0,0,52.52,13.405,Europe/Berlin,2027-06-21,02:48,13:08,17:33,22:02,23:14
        0,0,35.6892,51.389,Asia/Tehran,2026-12-18,05:47,12:01,14:36,17:11,18:04
        0,0,35.6892,51.389,Asia/Tehran,2027-03-21,04:52,12:12,15:38,18:32,19:22
        0,0,35.6892,51.389,Asia/Tehran,2027-06-21,03:14,12:06,15:55,19:42,20:44
        1,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,18:01
        1,1,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,14:06,15:53,18:01
        1,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,20:18
        1,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:42
        1,0,24.8607,67.0011,Asia/Karachi,2026-12-18,05:49,12:28,15:27,17:46,19:08
        1,1,24.8607,67.0011,Asia/Karachi,2026-12-18,05:49,12:28,16:10,17:46,19:08
        1,0,24.8607,67.0011,Asia/Karachi,2027-03-21,05:20,12:39,16:05,18:43,19:59
        1,0,24.8607,67.0011,Asia/Karachi,2027-06-21,04:14,12:34,15:55,19:24,20:53
        2,0,52.52,13.405,Europe/Berlin,2026-12-18,06:26,12:03,13:38,15:53,17:40
        2,0,52.52,13.405,Europe/Berlin,2027-03-21,04:32,12:14,15:30,18:21,19:56
        2,0,52.52,13.405,Europe/Berlin,2027-06-21,02:56,13:08,17:33,21:33,23:21
        2,0,40.7128,-74.006,America/New_York,2026-12-18,05:53,11:53,14:13,16:31,17:53
        2,0,40.7128,-74.006,America/New_York,2027-03-21,05:43,13:03,16:29,19:09,20:25
        2,0,40.7128,-74.006,America/New_York,2027-06-21,03:45,12:58,16:58,20:31,22:11
        3,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,17:54
        3,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,20:10
        3,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:35
        3,0,43.8563,18.4131,Europe/Sarajevo,2026-12-18,05:31,11:43,13:53,16:10,17:49
        3,0,43.8563,18.4131,Europe/Sarajevo,2027-03-21,04:12,11:54,15:17,17:59,19:31
        3,0,43.8563,18.4131,Europe/Sarajevo,2027-06-21,02:40,12:48,16:55,20:32,22:45
        3,0,59.3293,18.0686,Europe/Stockholm,2027-06-21,01:54,12:49,17:30,22:08,23:40
        4,0,52.52,13.405,Europe/Berlin,2026-12-18,06:02,12:03,13:38,15:53,17:23
        4,0,52.52,13.405,Europe/Berlin,2027-03-21,04:07,12:14,15:30,18:21,19:51
        4,0,52.52,13.405,Europe/Berlin,2027-06-21,02:31,13:08,17:33,21:33,23:03
        4,0,24.7136,46.6753,Asia/Riyadh,2026-12-18,05:08,11:50,14:48,17:08,18:38
        4,0,24.7136,46.6753,Asia/Riyadh,2027-02-20,05:05,12:07,15:23,17:50,19:50
        4,0,24.7136,46.6753,Asia/Riyadh,2027-03-21,04:39,12:01,15:26,18:05,19:35
        4,0,24.7136,46.6753,Asia/Riyadh,2027-06-21,03:33,11:55,15:16,18:45,20:15
        5,0,52.52,13.405,Europe/Berlin,2026-12-18,05:55,12:03,13:38,15:53,17:57
        5,0,52.52,13.405,Europe/Berlin,2027-03-21,04:00,12:14,15:30,18:21,20:14
        5,0,52.52,13.405,Europe/Berlin,2027-06-21,02:23,13:08,17:33,21:33,23:39
        5,0,30.0444,31.2357,Africa/Cairo,2026-12-18,05:12,11:52,14:40,16:58,18:21
        5,0,30.0444,31.2357,Africa/Cairo,2027-03-21,04:31,12:02,15:29,18:07,19:24
        5,0,30.0444,31.2357,Africa/Cairo,2027-06-21,04:08,12:57,16:32,19:59,21:33
        7,0,52.52,13.405,Europe/Berlin,2026-12-18,06:07,12:03,13:38,16:23,17:33
        7,0,52.52,13.405,Europe/Berlin,2027-03-21,04:13,12:14,15:30,18:45,19:49
        7,0,52.52,13.405,Europe/Berlin,2027-06-21,02:36,13:08,17:33,22:05,23:14
        7,0,35.6892,51.389,Asia/Tehran,2026-12-18,05:38,12:01,14:36,17:14,18:04
        7,0,35.6892,51.389,Asia/Tehran,2027-03-21,04:44,12:12,15:38,18:35,19:22
        7,0,35.6892,51.389,Asia/Tehran,2027-06-21,03:02,12:06,15:55,19:45,20:44
        8,0,52.52,13.405,Europe/Berlin,2026-12-18,05:55,12:03,13:38,15:53,17:23
        8,0,52.52,13.405,Europe/Berlin,2027-03-21,04:00,12:14,15:30,18:21,19:51
        8,0,52.52,13.405,Europe/Berlin,2027-06-21,02:23,13:08,17:33,21:33,23:03
        8,0,25.2048,55.2708,Asia/Dubai,2026-12-18,05:29,12:15,15:13,17:33,19:03
        8,0,25.2048,55.2708,Asia/Dubai,2027-02-20,05:27,12:33,15:48,18:16,19:46
        8,0,25.2048,55.2708,Asia/Dubai,2027-03-21,05:00,12:26,15:52,18:30,20:00
        8,0,25.2048,55.2708,Asia/Dubai,2027-06-21,03:51,12:21,15:43,19:12,20:42
        9,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,17:57
        9,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,20:14
        9,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:39
        9,0,29.3759,47.9774,Asia/Kuwait,2026-12-18,05:12,11:45,14:34,16:53,18:15
        9,0,29.3759,47.9774,Asia/Kuwait,2027-03-21,04:32,11:55,15:22,18:00,19:17
        9,0,29.3759,47.9774,Asia/Kuwait,2027-06-21,03:13,11:50,15:24,18:51,20:23
        10,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,17:23
        10,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,19:51
        10,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:03
        10,0,25.2854,51.531,Asia/Qatar,2026-12-18,04:52,11:30,14:28,16:47,18:17
        10,0,25.2854,51.531,Asia/Qatar,2027-02-20,04:48,11:48,15:03,17:31,19:01
        10,0,25.2854,51.531,Asia/Qatar,2027-03-21,04:21,11:41,15:07,17:45,19:15
        10,0,25.2854,51.531,Asia/Qatar,2027-06-21,03:15,11:36,14:58,18:27,19:57
        11,0,52.52,13.405,Europe/Berlin,2026-12-18,05:52,12:03,13:38,15:53,18:01
        11,0,52.52,13.405,Europe/Berlin,2027-03-21,03:56,12:14,15:30,18:21,20:18
        11,0,52.52,13.405,Europe/Berlin,2027-06-21,02:20,13:08,17:33,21:33,23:42
        11,0,1.3521,103.8198,Asia/Singapore,2026-12-18,05:36,13:01,16:26,19:03,20:18
        11,0,1.3521,103.8198,Asia/Singapore,2027-03-21,05:52,13:12,16:13,19:15,20:24
        11,0,1.3521,103.8198,Asia/Singapore,2027-06-21,05:36,13:06,16:33,19:12,20:28
        12,0,52.52,13.405,Europe/Berlin,2026-12-18,06:47,12:03,13:38,15:53,17:19
        12,0,52.52,13.405,Europe/Berlin,2027-03-21,04:53,12:14,15:30,18:21,19:35
        12,0,52.52,13.405,Europe/Berlin,2027-06-21,03:17,13:08,17:33,21:33,22:59
        12,0,48.8566,2.3522,Europe/Paris,2026-12-18,07:22,12:47,14:38,16:55,18:13
        12,0,48.8566,2.3522,Europe/Paris,2027-03-21,05:44,12:58,16:18,19:04,20:13
        12,0,48.8566,2.3522,Europe/Paris,2027-06-21,04:13,13:52,18:10,21:58,23:32
        13,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:08,13:42,16:00,17:54
        13,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:19,15:34,18:28,20:10
        13,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:13,17:37,21:40,23:35
        13,0,41.0082,28.9784,Europe/Istanbul,2026-12-18,06:44,13:06,15:24,17:45,19:11
        13,0,41.0082,28.9784,Europe/Istanbul,2027-03-21,05:34,13:16,16:40,19:24,20:44
        13,0,41.0082,28.9784,Europe/Istanbul,2027-06-21,03:24,13:11,17:11,20:47,22:38
        13,0,59.3293,18.0686,Europe/Stockholm,2027-06-21,01:54,12:54,17:34,22:15,23:40
        14,0,52.52,13.405,Europe/Berlin,2026-12-18,06:19,12:03,13:38,15:53,17:40
        14,0,52.52,13.405,Europe/Berlin,2027-03-21,04:25,12:14,15:30,18:21,19:56
        14,0,52.52,13.405,Europe/Berlin,2027-06-21,02:48,13:08,17:33,21:33,23:21
        14,0,55.7558,37.6173,Europe/Moscow,2026-12-18,06:49,12:26,13:44,15:57,17:55
        14,0,55.7558,37.6173,Europe/Moscow,2027-03-21,04:39,12:37,15:49,18:44,20:28
        14,0,55.7558,37.6173,Europe/Moscow,2027-06-21,02:01,12:31,17:03,21:18,22:55
        16,0,52.52,13.405,Europe/Berlin,2026-12-18,06:04,12:06,13:38,15:56,18:02
        16,0,52.52,13.405,Europe/Berlin,2027-03-21,04:09,12:17,15:30,18:24,20:19
        16,0,52.52,13.405,Europe/Berlin,2027-06-21,02:33,13:11,17:33,21:36,23:44
        16,0,25.2048,55.2708,Asia/Dubai,2026-12-18,05:36,12:18,15:13,17:36,18:55
        16,0,25.2048,55.2708,Asia/Dubai,2027-03-21,05:05,12:29,15:52,18:33,19:47
        16,0,25.2048,55.2708,Asia/Dubai,2027-06-21,03:59,12:24,15:43,19:15,20:43
        17,0,52.52,13.405,Europe/Berlin,2026-12-18,05:52,12:03,13:38,15:53,18:01
        17,0,52.52,13.405,Europe/Berlin,2027-03-21,03:56,12:14,15:30,18:21,20:18
        17,0,52.52,13.405,Europe/Berlin,2027-06-21,02:20,13:08,17:33,21:33,23:42
        17,0,3.139,101.6869,Asia/Kuala_Lumpur,2026-12-18,05:48,13:10,16:34,19:08,20:23
        17,0,3.139,101.6869,Asia/Kuala_Lumpur,2027-03-21,06:01,13:21,16:25,19:24,20:33
        17,0,3.139,101.6869,Asia/Kuala_Lumpur,2027-06-21,05:41,13:15,16:42,19:24,20:40
        18,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,18:01
        18,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,20:18
        18,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:42
        18,0,36.8065,10.1815,Africa/Tunis,2026-12-18,05:53,12:16,14:47,17:05,18:38
        18,0,36.8065,10.1815,Africa/Tunis,2027-03-21,04:55,12:27,15:53,18:32,19:58
        18,0,36.8065,10.1815,Africa/Tunis,2027-06-21,03:08,12:21,16:13,19:42,21:34
        19,0,36.7538,3.0588,Africa/Algiers,2026-12-18,06:22,12:44,15:16,17:34,19:02
        19,0,36.7538,3.0588,Africa/Algiers,2027-03-21,05:24,12:55,16:21,19:00,20:22
        19,0,36.7538,3.0588,Africa/Algiers,2027-06-21,03:37,12:50,16:41,20:10,21:54
        19,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:53,17:54
        19,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:21,20:10
        19,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:33,23:35
        20,0,52.52,13.405,Europe/Berlin,2026-12-18,05:52,12:03,13:38,15:53,18:01
        20,0,52.52,13.405,Europe/Berlin,2027-03-21,03:56,12:14,15:30,18:21,20:18
        20,0,52.52,13.405,Europe/Berlin,2027-06-21,02:20,13:08,17:33,21:33,23:42
        20,0,-6.2088,106.8456,Asia/Jakarta,2026-12-18,04:09,11:49,15:16,18:04,19:20
        20,0,-6.2088,106.8456,Asia/Jakarta,2027-03-21,04:40,12:00,15:12,18:03,19:12
        20,0,-6.2088,106.8456,Asia/Jakarta,2027-06-21,04:38,11:54,15:16,17:47,19:02
        21,0,52.52,13.405,Europe/Berlin,2026-12-18,05:58,12:08,13:38,15:58,17:54
        21,0,52.52,13.405,Europe/Berlin,2027-03-21,04:04,12:19,15:30,18:26,20:10
        21,0,52.52,13.405,Europe/Berlin,2027-06-21,02:27,13:13,17:33,21:38,23:35
        21,0,33.5731,-7.5898,Africa/Casablanca,2026-12-18,05:55,12:32,15:07,17:30,18:49
        21,0,33.5731,-7.5898,Africa/Casablanca,2027-03-21,05:05,12:43,16:04,18:47,20:01
        21,0,33.5731,-7.5898,Africa/Casablanca,2027-06-21,03:30,12:37,16:16,19:49,21:21
        22,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:08,13:38,15:56,17:13
        22,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:19,15:30,18:24,19:41
        22,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:13,17:33,21:36,22:53
        22,0,38.7223,-9.1393,Europe/Lisbon,2026-12-18,06:14,12:38,14:59,17:20,18:37
        22,0,38.7223,-9.1393,Europe/Lisbon,2027-03-21,05:10,12:49,16:10,18:52,20:09
        22,0,38.7223,-9.1393,Europe/Lisbon,2027-06-21,04:14,13:43,17:34,21:08,22:25
        23,0,31.9454,35.9284,Asia/Amman,2026-12-18,06:03,12:33,15:17,17:40,19:02
        23,0,31.9454,35.9284,Asia/Amman,2027-03-21,05:18,12:44,16:10,18:53,20:10
        23,0,31.9454,35.9284,Asia/Amman,2027-06-21,03:51,12:38,16:18,19:50,21:26
        23,0,52.52,13.405,Europe/Berlin,2026-12-18,06:05,12:03,13:38,15:58,18:01
        23,0,52.52,13.405,Europe/Berlin,2027-03-21,04:11,12:14,15:30,18:26,20:18
        23,0,52.52,13.405,Europe/Berlin,2027-06-21,02:34,13:08,17:33,21:38,23:42
        """

    struct Answer: Sendable, CustomTestStringConvertible {
        let method: Int
        let school: Int
        let latitude: Double
        let longitude: Double
        let zone: String
        let day: CivilDay
        let times: [String]

        var testDescription: String { "method \(method), \(zone), \(day.iso)" }
    }

    static let answers: [Answer] = serviceAnswers.split(separator: "\n").compactMap { line in
        let parts = line.trimmingCharacters(in: .whitespaces).split(separator: ",").map(String.init)
        guard parts.count == 11, let method = Int(parts[0]), let school = Int(parts[1]),
              let latitude = Double(parts[2]), let longitude = Double(parts[3]), let day = CivilDay(iso: parts[5])
        else { return nil }
        return Answer(
            method: method, school: school, latitude: latitude, longitude: longitude,
            zone: parts[4], day: day, times: Array(parts[6...])
        )
    }

    @Test func theAnswersWereRead() {
        #expect(Self.answers.count == 139)
        #expect(Set(Self.answers.map(\.method)) == Set(MethodCatalog.all.map(\.id)))
    }

    @Test(arguments: answers)
    func agreesWithTheService(_ answer: Answer) throws {
        let method = try #require(MethodCatalog.method(id: answer.method))
        let school = try #require(AsrSchool(rawValue: answer.school))
        let time = PlaceTime(identifier: answer.zone)
        let mine = PrayerCalculator.times(
            latitude: answer.latitude, longitude: answer.longitude, day: answer.day,
            timeZoneHours: time.offsetHours(on: answer.day), method: method, school: school
        )
        for (prayer, expected) in zip(Prayer.allCases, answer.times) {
            let got = try #require(mine[prayer.rawValue].flatMap { ClockTime($0) })
            let want = try #require(ClockTime(expected))
            let gap = abs((got.hour * 60 + got.minute) - (want.hour * 60 + want.minute))
            // Asr may differ by one minute; the others agree exactly.
            #expect(gap <= (prayer == .asr ? 1 : 0), "\(prayer.rawValue): \(mine[prayer.rawValue] ?? "-") vs \(expected)")
        }
    }

    @Test func everyMethodHasItsOwnNumberAndName() {
        #expect(Set(MethodCatalog.all.map(\.id)).count == MethodCatalog.all.count)
        #expect(MethodCatalog.all.allSatisfy { !$0.name.isEmpty })
    }

    @Test func countriesGetTheMethodOfTheirOwnAuthority() {
        #expect(MethodCatalog.recommended(forCountry: "TR").id == 13)
        #expect(MethodCatalog.recommended(forCountry: "sa").id == 4)
        #expect(MethodCatalog.recommended(forCountry: "AE").id == 16)
        #expect(MethodCatalog.recommended(forCountry: "EG").id == 5)
        #expect(MethodCatalog.recommended(forCountry: "FR").id == 12)
        // No authority of its own in the list: Muslim World League.
        #expect(MethodCatalog.recommended(forCountry: "DE").id == 3)
        #expect(MethodCatalog.recommended(forCountry: "BA").id == 3)
        #expect(MethodCatalog.recommended(forCountry: "").id == 3)
        #expect(MethodCatalog.recommendedSchool(forCountry: "PK") == .hanafi)
        #expect(MethodCatalog.recommendedSchool(forCountry: "TR") == .standard)
    }

    @Test func ummAlQuraWaitsLongerInRamadan() {
        #expect(CivilDay(year: 2027, month: 2, day: 20).isRamadan)
        #expect(!CivilDay(year: 2026, month: 12, day: 18).isRamadan)
    }
}
