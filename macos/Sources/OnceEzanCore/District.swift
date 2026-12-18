/// One district (ilçe) of a Turkish province (il), with the coordinates used for its prayer times.
public struct District: Hashable, Sendable, Decodable {
    public let il: String
    public let ilce: String
    public let lat: Double
    public let lon: Double

    /// "Kadıköy, İstanbul"
    public var label: String { "\(ilce), \(il)" }

    public var place: Place {
        Place(name: ilce, region: il, countryCode: "TR", latitude: lat, longitude: lon, timeZoneID: Place.turkeyZone)
    }
}
