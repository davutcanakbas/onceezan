/// The place whose ezan times the app follows: a city or district anywhere in the world.
public struct Place: Equatable, Sendable, Codable {
    /// "Kadıköy", "Sarajevo"
    public var name: String
    /// The province or state, when known: "İstanbul", "Bavaria".
    public var region: String
    /// Two letters, upper case: "TR", "DE", "SA". Empty when unknown.
    public var countryCode: String
    public var latitude: Double
    public var longitude: Double
    /// "Europe/Istanbul"
    public var timeZoneID: String

    public static let turkeyZone = "Europe/Istanbul"

    public init(
        name: String, region: String = "", countryCode: String,
        latitude: Double, longitude: Double, timeZoneID: String
    ) {
        self.name = name
        self.region = region
        self.countryCode = countryCode.uppercased()
        self.latitude = latitude
        self.longitude = longitude
        self.timeZoneID = timeZoneID
    }

    enum CodingKeys: String, CodingKey {
        case name, region, latitude, longitude
        case countryCode = "country"
        case timeZoneID = "time_zone"
    }

    /// "Kadıköy, İstanbul"
    public var label: String {
        region.isEmpty || region == name ? name : "\(name), \(region)"
    }

    /// For narrow places: the name alone when the region would make the line too long.
    public var shortLabel: String {
        label.count <= 28 ? label : name
    }

    public var time: PlaceTime {
        PlaceTime(identifier: timeZoneID)
    }

    /// True when the numbers can be a point on Earth.
    public var isValid: Bool {
        latitude.isFinite && longitude.isFinite
            && (-90.0...90.0).contains(latitude) && (-180.0...180.0).contains(longitude)
            && !name.isEmpty
    }
}
