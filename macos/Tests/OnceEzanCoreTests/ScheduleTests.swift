import Foundation
import Testing
@testable import OnceEzanCore

/// The same cases as `tests/test_scheduler.py` in the Windows app, plus the overlap rule.
struct ScheduleTests {
    let day = CivilDay(year: 2026, month: 12, day: 17)

    var days: [CivilDay: [Prayer: ClockTime]] {
        [
            day: [
                .fajr: ClockTime(hour: 6, minute: 44),
                .dhuhr: ClockTime(hour: 13, minute: 5),
                .asr: ClockTime(hour: 15, minute: 24),
                .maghrib: ClockTime(hour: 17, minute: 44),
                .isha: ClockTime(hour: 19, minute: 11),
            ]
        ]
    }

    func windows(enabled: Set<Prayer> = Set(Prayer.allCases), skip: String? = nil) -> [QuietWindow] {
        Schedule.windows(
            days: days, enabled: enabled, fadeDownSeconds: 90, quietMinutes: 6, fadeUpSeconds: 50, skip: skip,
            time: .turkey
        )
    }

    func moment(_ hour: Int, _ minute: Int, _ second: Int = 0) throws -> Date {
        try #require(PlaceTime.turkey.date(day, hour: hour, minute: minute, second: second))
    }

    @Test func fadeStartsBeforeTheEzanAndSilenceCoversTheCall() throws {
        let window = try #require(windows().first { $0.prayer == .dhuhr })
        #expect(window.quietStart == (try moment(13, 5)))
        #expect(window.fadeStart == (try moment(13, 3, 30)))
        #expect(window.quietEnd == (try moment(13, 11)))
        #expect(window.fadeEnd == (try moment(13, 11, 50)))
        #expect(window.key == "2026-12-17:dhuhr")
    }

    @Test func phases() throws {
        let window = try #require(windows().first { $0.prayer == .dhuhr })
        #expect(window.phase(at: try moment(13, 4)) == .down)
        #expect(window.phase(at: try moment(13, 5)) == .quiet)
        #expect(window.phase(at: try moment(13, 11)) == .up)
        #expect(window.phase(at: try moment(13, 12)) == nil)
    }

    @Test func disabledAndSkippedPrayersAreLeftOut() {
        let enabled = Set(Prayer.allCases).subtracting([.asr])
        let names = windows(enabled: enabled, skip: "2026-12-17:fajr").map(\.prayer)
        #expect(!names.contains(.asr))
        #expect(!names.contains(.fajr))
        #expect(names.contains(.dhuhr))
    }

    @Test func nextEzanAndActiveWindow() throws {
        let all = windows()
        let now = try moment(13, 6)
        let active = try #require(Schedule.active(in: all, at: now))
        #expect(active.phase == .quiet)
        #expect(active.window.prayer == .dhuhr)
        #expect(Schedule.next(in: all, after: now)?.prayer == .asr)
    }

    @Test func windowsComeInTimeOrder() {
        #expect(windows().map(\.prayer) == [.fajr, .dhuhr, .asr, .maghrib, .isha])
    }

    @Test func anEarlierWindowEndsWhenTheNextOneStarts() throws {
        let close: [CivilDay: [Prayer: ClockTime]] = [
            day: [.maghrib: ClockTime(hour: 17, minute: 44), .isha: ClockTime(hour: 17, minute: 48)]
        ]
        let pair = Schedule.windows(
            days: close, enabled: [.maghrib, .isha], fadeDownSeconds: 30, quietMinutes: 10, fadeUpSeconds: 30,
            time: .turkey
        )
        #expect(pair.count == 2)
        let ishaFadeStart = try moment(17, 47, 30)
        #expect(pair[0].quietEnd == ishaFadeStart)
        #expect(pair[0].fadeEnd == ishaFadeStart)
        #expect(pair[1].fadeStart == ishaFadeStart)
        #expect(Schedule.active(in: pair, at: ishaFadeStart)?.window.prayer == .isha)
    }

    @Test func ezanTimesAreTurkeyClockTimes() throws {
        // 13:05 in Turkey is 10:05 UTC, whatever zone the Mac is set to.
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        let parts = utc.dateComponents([.hour, .minute], from: try moment(13, 5))
        #expect(parts.hour == 10)
        #expect(parts.minute == 5)
        #expect(PlaceTime.turkey.clock(try moment(13, 5)) == "13:05")
        #expect(PlaceTime.turkey.clock(try moment(13, 3, 30), seconds: true) == "13:03:30")
    }

    @Test func aPlaceInAnotherZoneUsesItsOwnClock() throws {
        // 13:05 in Berlin in December is 12:05 UTC, and the day there is the day of that place.
        let berlin = PlaceTime(identifier: "Europe/Berlin")
        let all = Schedule.windows(
            days: days, enabled: [.dhuhr], fadeDownSeconds: 30, quietMinutes: 2, fadeUpSeconds: 30, time: berlin
        )
        let start = try #require(all.first?.quietStart)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        #expect(utc.component(.hour, from: start) == 12)
        #expect(berlin.clock(start) == "13:05")
        #expect(berlin.day(of: start) == day)
        // Half past midnight in Auckland is still the day before in Turkey.
        let auckland = PlaceTime(identifier: "Pacific/Auckland")
        let late = try #require(auckland.date(day, hour: 0, minute: 30))
        #expect(PlaceTime.turkey.day(of: late) == day.adding(days: -1))
    }

    @Test func farNorthNightPrayersCrossMidnight() throws {
        // Stockholm at midsummer: isha reads 00:40 and belongs to the night after that day's maghrib;
        // fajr reads 23:50 and belongs to the night before.
        let stockholm = PlaceTime(identifier: "Europe/Stockholm")
        let midsummer = CivilDay(year: 2026, month: 6, day: 21)
        let north: [CivilDay: [Prayer: ClockTime]] = [
            midsummer: [
                .fajr: ClockTime(hour: 23, minute: 50),
                .dhuhr: ClockTime(hour: 12, minute: 50),
                .maghrib: ClockTime(hour: 22, minute: 10),
                .isha: ClockTime(hour: 0, minute: 40),
            ]
        ]
        let all = Schedule.windows(
            days: north, enabled: Set(Prayer.allCases), fadeDownSeconds: 30, quietMinutes: 2, fadeUpSeconds: 30,
            time: stockholm
        )
        #expect(all.map(\.prayer) == [.fajr, .dhuhr, .maghrib, .isha])
        let isha = try #require(all.last)
        #expect(stockholm.day(of: isha.quietStart) == midsummer.adding(days: 1))
        #expect(stockholm.clock(isha.quietStart) == "00:40")
        #expect(isha.key == "2026-06-21:isha")
        let fajr = try #require(all.first)
        #expect(stockholm.day(of: fajr.quietStart) == midsummer.adding(days: -1))
    }

    @Test func ordinaryTimesStayOnTheirOwnDay() {
        let clock = ClockTime(hour: 19, minute: 11)
        let times: [Prayer: ClockTime] = [.dhuhr: ClockTime(hour: 13, minute: 5), .maghrib: ClockTime(hour: 17, minute: 44)]
        #expect(Schedule.dayShift(of: .isha, at: clock, among: times) == 0)
        #expect(Schedule.dayShift(of: .fajr, at: ClockTime(hour: 6, minute: 44), among: times) == 0)
        #expect(Schedule.dayShift(of: .maghrib, at: ClockTime(hour: 0, minute: 5), among: times) == 0)
    }

    @Test func daysRollOverMonthsAndYears() {
        #expect(CivilDay(year: 2026, month: 12, day: 31).adding(days: 1) == CivilDay(year: 2027, month: 1, day: 1))
        #expect(CivilDay(year: 2026, month: 3, day: 1).adding(days: -1) == CivilDay(year: 2026, month: 2, day: 28))
        #expect(CivilDay(year: 2026, month: 12, day: 7).iso == "2026-12-07")
        #expect(CivilDay(iso: "2026-12-07") == CivilDay(year: 2026, month: 12, day: 7))
    }
}
