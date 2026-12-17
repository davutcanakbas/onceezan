/// Which of the five ezans the app acts on.
public struct PrayerSelection: Equatable, Sendable, Codable {
    public var fajr = true
    public var dhuhr = true
    public var asr = true
    public var maghrib = true
    public var isha = true

    public init() {}

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        fajr = (try? values.decode(Bool.self, forKey: .fajr)) ?? true
        dhuhr = (try? values.decode(Bool.self, forKey: .dhuhr)) ?? true
        asr = (try? values.decode(Bool.self, forKey: .asr)) ?? true
        maghrib = (try? values.decode(Bool.self, forKey: .maghrib)) ?? true
        isha = (try? values.decode(Bool.self, forKey: .isha)) ?? true
    }

    public subscript(prayer: Prayer) -> Bool {
        get {
            switch prayer {
            case .fajr: fajr
            case .dhuhr: dhuhr
            case .asr: asr
            case .maghrib: maghrib
            case .isha: isha
            }
        }
        set {
            switch prayer {
            case .fajr: fajr = newValue
            case .dhuhr: dhuhr = newValue
            case .asr: asr = newValue
            case .maghrib: maghrib = newValue
            case .isha: isha = newValue
            }
        }
    }

    public var enabled: Set<Prayer> {
        Set(Prayer.allCases.filter { self[$0] })
    }
}
