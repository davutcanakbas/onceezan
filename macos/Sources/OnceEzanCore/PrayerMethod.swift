/// One authority's way of working out prayer times.
///
/// The numbers are those of the Aladhan service, so that times worked out on this Mac
/// agree with the times it sends. Each one was compared with the service's answers.
public struct PrayerMethod: Sendable, Equatable, Identifiable {
    /// The service's number for this method.
    public let id: Int
    /// A proper name, the same in every language.
    public let name: String
    let fajrAngle: Double
    let isha: NightRule
    let maghrib: SunsetRule
    /// Minutes added after the solar calculation.
    let offsets: [Prayer: Double]
    /// Umm al-Qura keeps isha 120 minutes after maghrib in Ramadan instead of 90.
    let longerIshaInRamadan: Bool

    init(
        _ id: Int, _ name: String, fajr: Double, isha: NightRule, maghrib: SunsetRule = .sunset,
        offsets: [Prayer: Double] = [:], longerIshaInRamadan: Bool = false
    ) {
        self.id = id
        self.name = name
        fajrAngle = fajr
        self.isha = isha
        self.maghrib = maghrib
        self.offsets = offsets
        self.longerIshaInRamadan = longerIshaInRamadan
    }
}
