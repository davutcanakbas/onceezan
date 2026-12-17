import CoreLocation
import OnceEzanCore

/// Turns the Mac's position into the town it is in.
enum PlaceResolver {
    /// Two decimals, about one kilometre: enough for prayer times, and not the user's exact position.
    nonisolated static func rounded(_ degrees: Double) -> Double {
        (degrees * 100).rounded() / 100
    }

    /// The town at a position, named in the given language. Nil when Apple's service cannot be reached.
    static func town(latitude: Double, longitude: Double, locale: Locale) async -> Place? {
        let position = CLLocation(latitude: latitude, longitude: longitude)
        guard let mark = try? await CLGeocoder().reverseGeocodeLocation(position, preferredLocale: locale).first,
              let name = mark.locality ?? mark.subAdministrativeArea ?? mark.administrativeArea ?? mark.name
        else { return nil }
        let place = Place(
            name: name,
            region: mark.administrativeArea ?? "",
            countryCode: mark.isoCountryCode ?? "",
            latitude: rounded(latitude),
            longitude: rounded(longitude),
            timeZoneID: (mark.timeZone ?? .current).identifier
        )
        return place.isValid ? place : nil
    }

    /// With no connection: the Mac's own time zone and region tell enough to calculate.
    static func fallback(latitude: Double, longitude: Double) -> Place {
        let zone = TimeZone.current
        let city = zone.identifier.split(separator: "/").last.map { String($0).replacing("_", with: " ") }
            ?? zone.identifier
        return Place(
            name: city,
            countryCode: Locale.current.region?.identifier ?? "",
            latitude: rounded(latitude),
            longitude: rounded(longitude),
            timeZoneID: zone.identifier
        )
    }
}
