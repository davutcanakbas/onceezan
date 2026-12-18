/// The five daily prayers the app acts on. Sunrise is not one of them.
/// Their names in each language are in `Texts`.
public enum Prayer: String, CaseIterable, Sendable, Codable, Identifiable {
    case fajr, dhuhr, asr, maghrib, isha

    public var id: String { rawValue }
}
