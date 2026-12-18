import Foundation

/// Everything the app remembers between launches. Stored as `ayarlar.json`.
public struct Settings: Equatable, Sendable, Codable {
    /// The place whose ezan times the app follows. Nil until the user chooses one.
    public var place: Place?
    /// The province and district shown in Turkey's two pickers.
    public var il = ""
    public var ilce = ""
    /// The calculation method's number. Nil follows the country of the place.
    public var methodID: Int?
    /// Nil follows the country of the place.
    public var asrSchool: AsrSchool?
    /// "tr", "en", "ar"… Nil follows the Mac's language.
    public var language: String?
    /// Seconds the sound takes to go down before the ezan (5...180).
    public var fadeDownSeconds = 5
    /// Minutes the music stays paused (1...30).
    public var quietMinutes = 2
    /// Seconds the sound takes to come back (5...180).
    public var fadeUpSeconds = 5
    public var prayers = PrayerSelection()
    public var launchAtLogin = true
    public var showsMenuBarIcon = true
    public var enabled = true
    /// Press play/pause at the ezan. Needs the Accessibility permission.
    public var pauseMedia = true
    /// Leave the sound alone while an app has the microphone open (a call).
    public var respectCalls = true
    /// Key of one ezan the user asked to skip.
    public var skip: String?
    /// The last volume the user had, so a volume of zero is never taken as "theirs".
    public var rememberedVolume: Double?
    /// True while the app holds the sound down. Still true at launch means the last run ended mid-ezan.
    public var holding = false

    public init() {}

    public var located: Bool { place != nil }

    /// The method in use: the user's choice, or the one that suits the place's country.
    public var method: PrayerMethod {
        methodID.flatMap(MethodCatalog.method(id:)) ?? recommendedMethod
    }

    public var recommendedMethod: PrayerMethod {
        MethodCatalog.recommended(forCountry: place?.countryCode ?? "")
    }

    public var school: AsrSchool {
        asrSchool ?? MethodCatalog.recommendedSchool(forCountry: place?.countryCode ?? "")
    }

    enum CodingKeys: String, CodingKey {
        case place, il, ilce, language, prayers, enabled, skip, holding
        case methodID = "method"
        case asrSchool = "asr_school"
        case fadeDownSeconds = "fade_down_seconds"
        case quietMinutes = "quiet_minutes"
        case fadeUpSeconds = "fade_up_seconds"
        case launchAtLogin = "launch_at_login"
        case showsMenuBarIcon = "menu_bar_icon"
        case pauseMedia = "pause_media"
        case respectCalls = "respect_calls"
        case rememberedVolume = "remembered_volume"
    }

    /// The first version kept a Turkish district as two bare numbers.
    private enum LegacyKeys: String, CodingKey {
        case lat, lon
    }

    /// Reads a settings file leniently: a missing or odd value falls back to its default.
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)

        func bool(_ key: CodingKeys, _ fallback: Bool) -> Bool {
            (try? values.decode(Bool.self, forKey: key)) ?? fallback
        }
        func clamped(_ key: CodingKeys, _ fallback: Int, _ range: ClosedRange<Int>) -> Int {
            guard let number = try? values.decode(Int.self, forKey: key) else { return fallback }
            return min(range.upperBound, max(range.lowerBound, number))
        }

        il = (try? values.decode(String.self, forKey: .il)) ?? ""
        ilce = (try? values.decode(String.self, forKey: .ilce)) ?? ""
        if let stored = try? values.decode(Place.self, forKey: .place), stored.isValid {
            place = stored
        } else if let legacy = try? decoder.container(keyedBy: LegacyKeys.self),
                  let latitude = try? legacy.decode(Double.self, forKey: .lat),
                  let longitude = try? legacy.decode(Double.self, forKey: .lon) {
            let old = Place(
                name: ilce.isEmpty ? il : ilce, region: ilce.isEmpty ? "" : il, countryCode: "TR",
                latitude: latitude, longitude: longitude, timeZoneID: Place.turkeyZone
            )
            place = old.isValid ? old : nil
        }
        if let number = try? values.decode(Int.self, forKey: .methodID), MethodCatalog.method(id: number) != nil {
            methodID = number
        }
        asrSchool = try? values.decode(AsrSchool.self, forKey: .asrSchool)
        if let code = try? values.decode(String.self, forKey: .language), Language(rawValue: code) != nil {
            language = code
        }
        fadeDownSeconds = clamped(.fadeDownSeconds, 5, 5...180)
        quietMinutes = clamped(.quietMinutes, 2, 1...30)
        fadeUpSeconds = clamped(.fadeUpSeconds, 5, 5...180)
        prayers = (try? values.decode(PrayerSelection.self, forKey: .prayers)) ?? PrayerSelection()
        launchAtLogin = bool(.launchAtLogin, true)
        showsMenuBarIcon = bool(.showsMenuBarIcon, true)
        enabled = bool(.enabled, true)
        pauseMedia = bool(.pauseMedia, true)
        respectCalls = bool(.respectCalls, true)
        skip = try? values.decode(String.self, forKey: .skip)
        if let volume = try? values.decode(Double.self, forKey: .rememberedVolume), volume.isFinite {
            rememberedVolume = min(1.0, max(0.0, volume))
        }
        holding = bool(.holding, false)
    }

    /// Reads the settings file. A missing, oversized or damaged file gives the defaults.
    public static func load(from url: URL) -> Settings {
        guard let data = try? Data(contentsOf: url), data.count <= 256_000,
              let settings = try? JSONDecoder().decode(Settings.self, from: data)
        else { return Settings() }
        return settings
    }

    public func save(to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(self).write(to: url, options: .atomic)
    }
}
