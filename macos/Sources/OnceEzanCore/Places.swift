import Foundation

/// Turkey's provinces and districts.
public struct Places: Sendable {
    public let districts: [District]
    /// Province names in Turkish alphabet order.
    public let iller: [String]
    private let byIl: [String: [District]]

    public init(districts: [District]) {
        self.districts = districts
        var grouped = Dictionary(grouping: districts, by: \.il)
        for name in grouped.keys {
            grouped[name]?.sort { TurkishText.precedes($0.ilce, $1.ilce) }
        }
        byIl = grouped
        iller = grouped.keys.sorted(by: TurkishText.precedes)
    }

    public static func load(from url: URL) throws -> Places {
        let districts = try JSONDecoder().decode([District].self, from: Data(contentsOf: url))
        return Places(districts: districts)
    }

    /// District names of one province, in Turkish alphabet order.
    public func ilceler(of il: String) -> [String] {
        byIl[il]?.map(\.ilce) ?? []
    }

    /// Finds a district by name. Upper and lower case do not matter.
    public func find(il: String, ilce: String) -> District? {
        let wantedIl = TurkishText.lowercased(il.trimmingCharacters(in: .whitespaces))
        let wantedIlce = TurkishText.lowercased(ilce.trimmingCharacters(in: .whitespaces))
        return districts.first {
            TurkishText.lowercased($0.il) == wantedIl && TurkishText.lowercased($0.ilce) == wantedIlce
        }
    }

    /// The district whose centre is closest to a point.
    public func nearest(latitude: Double, longitude: Double) -> District? {
        let eastScale = cos(latitude * .pi / 180.0)
        func squaredDistance(_ district: District) -> Double {
            let north = (district.lat - latitude) * 111.0
            let east = (district.lon - longitude) * 111.0 * eastScale
            return north * north + east * east
        }
        return districts.min { squaredDistance($0) < squaredDistance($1) }
    }
}
