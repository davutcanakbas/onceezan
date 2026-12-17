/// The calculation methods the app offers, and which one suits which country.
public enum MethodCatalog {
    public static let diyanet = PrayerMethod(
        13, "Diyanet (Türkiye)", fajr: 18, isha: .angle(17), offsets: [.dhuhr: 5, .asr: 4, .maghrib: 7]
    )
    public static let muslimWorldLeague = PrayerMethod(3, "Muslim World League", fajr: 18, isha: .angle(17))

    /// In the order shown to the user: the two most common first, then by region.
    public static let all: [PrayerMethod] = [
        diyanet,
        muslimWorldLeague,
        PrayerMethod(4, "Umm al-Qura (Makkah)", fajr: 18.5, isha: .minutesAfterMaghrib(90), longerIshaInRamadan: true),
        PrayerMethod(5, "Egyptian General Authority", fajr: 19.5, isha: .angle(17.5)),
        PrayerMethod(8, "Gulf Region", fajr: 19.5, isha: .minutesAfterMaghrib(90)),
        PrayerMethod(16, "Dubai", fajr: 18.2, isha: .angle(18.2), offsets: [.dhuhr: 3, .maghrib: 3]),
        PrayerMethod(9, "Kuwait", fajr: 18, isha: .angle(17.5)),
        PrayerMethod(10, "Qatar", fajr: 18, isha: .minutesAfterMaghrib(90)),
        PrayerMethod(23, "Jordan (Awqaf)", fajr: 18, isha: .angle(18), maghrib: .minutesAfterSunset(5)),
        PrayerMethod(7, "Tehran (Institute of Geophysics)", fajr: 17.7, isha: .angle(14), maghrib: .angle(4.5)),
        PrayerMethod(0, "Jafari (Qum)", fajr: 16, isha: .angle(14), maghrib: .angle(4)),
        PrayerMethod(12, "UOIF (France)", fajr: 12, isha: .angle(12)),
        PrayerMethod(
            22, "Lisbon (Portugal)", fajr: 18, isha: .minutesAfterMaghrib(77), maghrib: .minutesAfterSunset(3),
            offsets: [.dhuhr: 5]
        ),
        PrayerMethod(14, "Russia (Spiritual Administration)", fajr: 16, isha: .angle(15)),
        PrayerMethod(21, "Morocco", fajr: 19, isha: .angle(17), offsets: [.dhuhr: 5, .maghrib: 5]),
        PrayerMethod(19, "Algeria", fajr: 18, isha: .angle(17)),
        PrayerMethod(18, "Tunisia", fajr: 18, isha: .angle(18)),
        PrayerMethod(2, "ISNA (North America)", fajr: 15, isha: .angle(15)),
        PrayerMethod(1, "Karachi (University of Islamic Sciences)", fajr: 18, isha: .angle(18)),
        PrayerMethod(17, "JAKIM (Malaysia)", fajr: 20, isha: .angle(18)),
        PrayerMethod(20, "KEMENAG (Indonesia)", fajr: 20, isha: .angle(18)),
        PrayerMethod(11, "MUIS (Singapore)", fajr: 20, isha: .angle(18)),
    ]

    public static func method(id: Int) -> PrayerMethod? {
        all.first { $0.id == id }
    }

    /// The method closest to a country's official timetable. Muslim World League where none is specific.
    public static func recommended(forCountry code: String) -> PrayerMethod {
        method(id: recommendedIDs[code.uppercased()] ?? muslimWorldLeague.id) ?? muslimWorldLeague
    }

    /// Hanafi where that is what the country's timetables print.
    public static func recommendedSchool(forCountry code: String) -> AsrSchool {
        hanafiCountries.contains(code.uppercased()) ? .hanafi : .standard
    }

    private static let recommendedIDs: [String: Int] = [
        "TR": 13, "CY": 13, "AZ": 13,
        "SA": 4, "YE": 4,
        "AE": 16, "OM": 8, "BH": 8, "KW": 9, "QA": 10,
        "EG": 5, "SD": 5, "LY": 5, "SY": 5, "LB": 5, "PS": 5, "IL": 5,
        "JO": 23, "IR": 7,
        "MA": 21, "DZ": 19, "TN": 18,
        "FR": 12, "PT": 22, "RU": 14,
        "US": 2, "CA": 2,
        "PK": 1, "IN": 1, "BD": 1, "AF": 1,
        "MY": 17, "BN": 17, "ID": 20, "SG": 11,
    ]

    private static let hanafiCountries: Set<String> = ["PK", "IN", "BD", "AF"]
}
