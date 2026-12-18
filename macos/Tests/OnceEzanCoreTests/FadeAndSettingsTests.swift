import Foundation
import Testing
@testable import OnceEzanCore

struct FadeAndSettingsTests {
    // The same cases as `tests/test_audio.py` in the Windows app.
    @Test func fadeDownStartsAtTheLevelEndsAtZeroAndNeverRises() {
        #expect(abs(FadeCurve.scalar(start: 0.8, end: 0.0, progress: 0.0) - 0.8) < 0.001)
        #expect(FadeCurve.scalar(start: 0.8, end: 0.0, progress: 1.0) == 0.0)
        var previous = FadeCurve.scalar(start: 0.8, end: 0.0, progress: 0.0)
        for step in 1...10 {
            let current = FadeCurve.scalar(start: 0.8, end: 0.0, progress: Double(step) / 10)
            #expect(current <= previous + 1e-9)
            previous = current
        }
    }

    @Test func fadeUpReachesTheSavedLevelAndNeverFalls() {
        #expect(FadeCurve.scalar(start: 0.0, end: 0.64, progress: 0.0) == 0.0)
        #expect(abs(FadeCurve.scalar(start: 0.0, end: 0.64, progress: 1.0) - 0.64) < 0.001)
        var previous = 0.0
        for step in 1...10 {
            let current = FadeCurve.scalar(start: 0.0, end: 0.64, progress: Double(step) / 10)
            #expect(current >= previous - 1e-9)
            previous = current
        }
    }

    @Test func settingsSurviveARoundTrip() throws {
        var settings = Settings()
        settings.il = "İstanbul"
        settings.ilce = "Kadıköy"
        settings.place = Place(
            name: "Sarajevo", region: "Federation of Bosnia and Herzegovina", countryCode: "BA",
            latitude: 43.8563, longitude: 18.4131, timeZoneID: "Europe/Sarajevo"
        )
        settings.methodID = 4
        settings.asrSchool = .hanafi
        settings.language = "de"
        settings.showsMenuBarIcon = false
        settings.quietMinutes = 7
        settings.prayers[.asr] = false
        settings.rememberedVolume = 0.4
        let decoded = try JSONDecoder().decode(Settings.self, from: JSONEncoder().encode(settings))
        #expect(decoded == settings)
        #expect(decoded.located)
        #expect(decoded.prayers.enabled == [.fajr, .dhuhr, .maghrib, .isha])
        #expect(decoded.method.id == 4)
        #expect(decoded.school == .hanafi)
    }

    @Test func settingsOfTheFirstVersionBecomeATurkishPlace() throws {
        let json = #"{"il": "Edirne", "ilce": "Merkez", "lat": 41.6772, "lon": 26.5557, "launch_at_login": true}"#
        let settings = try JSONDecoder().decode(Settings.self, from: Data(json.utf8))
        let place = try #require(settings.place)
        #expect(place.name == "Merkez")
        #expect(place.region == "Edirne")
        #expect(place.label == "Merkez, Edirne")
        #expect(place.countryCode == "TR")
        #expect(place.timeZoneID == "Europe/Istanbul")
        #expect(abs(place.latitude - 41.6772) < 1e-9)
        #expect(settings.method.id == 13)
        #expect(settings.school == .standard)
        #expect(settings.language == nil)
        #expect(settings.showsMenuBarIcon)
        // Saved again, it reads back as the same place.
        let again = try JSONDecoder().decode(Settings.self, from: JSONEncoder().encode(settings))
        #expect(again.place == place)
    }

    @Test func theMethodFollowsTheCountryUntilTheUserChooses() {
        var settings = Settings()
        #expect(settings.method.id == 3)
        settings.place = Place(name: "Riyadh", countryCode: "SA", latitude: 24.71, longitude: 46.68, timeZoneID: "Asia/Riyadh")
        #expect(settings.method.id == 4)
        settings.place = Place(name: "Lahore", countryCode: "PK", latitude: 31.55, longitude: 74.34, timeZoneID: "Asia/Karachi")
        #expect(settings.method.id == 1)
        #expect(settings.school == .hanafi)
        settings.methodID = 3
        settings.asrSchool = .standard
        #expect(settings.method.id == 3)
        #expect(settings.school == .standard)
    }

    @Test func unknownMethodsAndLanguagesAreIgnored() throws {
        let json = #"{"method": 99, "language": "xx", "asr_school": 7}"#
        let settings = try JSONDecoder().decode(Settings.self, from: Data(json.utf8))
        #expect(settings.methodID == nil)
        #expect(settings.language == nil)
        #expect(settings.asrSchool == nil)
    }

    @Test func oddValuesFallBackToSafeOnes() throws {
        let json = #"{"lat": 999, "lon": 29, "quiet_minutes": 500, "fade_down_seconds": 1, "remembered_volume": 7, "prayers": {"asr": false}}"#
        let settings = try JSONDecoder().decode(Settings.self, from: Data(json.utf8))
        #expect(!settings.located)
        #expect(settings.quietMinutes == 30)
        #expect(settings.fadeDownSeconds == 5)
        #expect(settings.rememberedVolume == 1.0)
        #expect(settings.prayers.asr == false)
        #expect(settings.prayers.fajr)
        #expect(settings.enabled)
    }

    @Test func aMissingSettingsFileGivesDefaults() {
        let settings = Settings.load(from: URL(filePath: "/nonexistent/ayarlar.json"))
        #expect(settings == Settings())
        #expect(settings.quietMinutes == 2)
    }

    @Test func theCacheKeepsOnePlaceAndThreeMonths() {
        let day: DayTimes = ["fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"]
        var month: MonthTimes = [:]
        for number in 1...30 {
            month[CivilDay(year: 2026, month: 12, day: number).iso] = day
        }
        let diyanet = TimesCache.variant(method: MethodCatalog.diyanet, school: .standard, zoneID: Place.turkeyZone)
        #expect(diyanet == "13-0-Europe/Istanbul")
        var cache = TimesCache()
        cache.store(month, monthKey: "2026-12", latitude: 41.0, longitude: 29.0, variant: diyanet)
        let seventeenth = CivilDay(year: 2026, month: 12, day: 17)
        #expect(cache.day(seventeenth, latitude: 41.0, longitude: 29.0, variant: diyanet) == day)
        #expect(cache.day(seventeenth, latitude: 39.9, longitude: 32.8, variant: diyanet) == nil)
        #expect(cache.hasMonth("2026-12", latitude: 41.0, longitude: 29.0, variant: diyanet))
        #expect(!cache.hasMonth("2027-01", latitude: 41.0, longitude: 29.0, variant: diyanet))

        for key in ["2027-01", "2027-02", "2027-03"] {
            cache.store(month, monthKey: key, latitude: 41.0, longitude: 29.0, variant: diyanet)
        }
        #expect(cache.months.keys.sorted() == ["2027-01", "2027-02", "2027-03"])

        cache.store(month, monthKey: "2027-03", latitude: 39.9, longitude: 32.8, variant: diyanet)
        #expect(cache.months.keys.sorted() == ["2027-03"])
        #expect(cache.day(seventeenth, latitude: 41.0, longitude: 29.0, variant: diyanet) == nil)
    }

    @Test func singleDaysAreAddedToTheirMonths() {
        let day: DayTimes = ["fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"]
        let variant = TimesCache.variant(method: MethodCatalog.diyanet, school: .standard, zoneID: Place.turkeyZone)
        var cache = TimesCache()
        cache.storeDays(["2026-12-31": day], latitude: 41.0, longitude: 29.0, variant: variant)
        cache.storeDays(["2027-01-01": day, "2027-01-02": day], latitude: 41.0, longitude: 29.0, variant: variant)
        #expect(cache.day(CivilDay(year: 2026, month: 12, day: 31), latitude: 41.0, longitude: 29.0, variant: variant) == day)
        #expect(cache.day(CivilDay(year: 2027, month: 1, day: 2), latitude: 41.0, longitude: 29.0, variant: variant) == day)
        #expect(cache.months["2027-01"]?.count == 2)
        // A few days are not a whole month: the month is asked for again later.
        #expect(!cache.hasMonth("2027-01", latitude: 41.0, longitude: 29.0, variant: variant))
        // Another place starts afresh.
        cache.storeDays(["2027-01-03": day], latitude: 52.5, longitude: 13.4, variant: variant)
        #expect(cache.months["2027-01"]?.count == 1)
        #expect(cache.months["2026-12"] == nil)
    }

    @Test func anotherMethodThrowsTheOldMonthsAway() {
        let day: DayTimes = ["fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"]
        var month: MonthTimes = [:]
        for number in 1...30 {
            month[CivilDay(year: 2026, month: 12, day: number).iso] = day
        }
        let diyanet = TimesCache.variant(method: MethodCatalog.diyanet, school: .standard, zoneID: Place.turkeyZone)
        let league = TimesCache.variant(method: MethodCatalog.muslimWorldLeague, school: .standard, zoneID: Place.turkeyZone)
        let hanafi = TimesCache.variant(method: MethodCatalog.diyanet, school: .hanafi, zoneID: Place.turkeyZone)
        var cache = TimesCache()
        cache.store(month, monthKey: "2026-12", latitude: 41.0, longitude: 29.0, variant: diyanet)
        let seventeenth = CivilDay(year: 2026, month: 12, day: 17)
        #expect(cache.day(seventeenth, latitude: 41.0, longitude: 29.0, variant: league) == nil)
        #expect(cache.day(seventeenth, latitude: 41.0, longitude: 29.0, variant: hanafi) == nil)
        cache.store(month, monthKey: "2027-01", latitude: 41.0, longitude: 29.0, variant: league)
        #expect(cache.months.keys.sorted() == ["2027-01"])
        // A cache file of the first version has no variant: it is asked for again.
        let old = try? JSONDecoder().decode(TimesCache.self, from: Data(#"{"lat": 41.0, "lon": 29.0, "months": {}}"#.utf8))
        #expect(old?.isSame(latitude: 41.0, longitude: 29.0, variant: diyanet) == false)
    }
}
