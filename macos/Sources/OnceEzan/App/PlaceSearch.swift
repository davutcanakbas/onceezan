import MapKit
import Observation
import OnceEzanCore

/// City search with Apple's own place search: suggestions while the user types, any country.
@Observable
final class PlaceSearch: NSObject, MKLocalSearchCompleterDelegate {
    /// What the user has typed so far.
    var query = "" {
        didSet {
            if query != oldValue {
                queryChanged()
            }
        }
    }

    private(set) var suggestions: [PlaceSuggestion] = []
    private(set) var isSearching = false
    private(set) var hasFailed = false
    /// True while the chosen suggestion is being looked up.
    private(set) var isResolving = false

    @ObservationIgnored private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = .address
        if #available(macOS 15.0, *) {
            // Towns and cities only, no streets.
            completer.addressFilter = MKAddressFilter(including: .locality)
        }
    }

    /// True when the user has typed enough to search with.
    var hasQuery: Bool { trimmedQuery.count >= 2 }

    func clear() {
        query = ""
    }

    /// Finds where a suggestion is: its coordinates, country and time zone.
    func resolve(_ suggestion: PlaceSuggestion) async -> Place? {
        isResolving = true
        defer { isResolving = false }
        let request = MKLocalSearch.Request(completion: suggestion.completion)
        request.resultTypes = .address
        guard let item = try? await MKLocalSearch(request: request).start().mapItems.first else {
            hasFailed = true
            return nil
        }
        let mark = item.placemark
        let place = Place(
            name: mark.locality ?? item.name ?? suggestion.title,
            region: mark.administrativeArea ?? "",
            countryCode: mark.isoCountryCode ?? "",
            latitude: PlaceResolver.rounded(mark.coordinate.latitude),
            longitude: PlaceResolver.rounded(mark.coordinate.longitude),
            timeZoneID: (item.timeZone ?? mark.timeZone ?? .current).identifier
        )
        return place.isValid ? place : nil
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func queryChanged() {
        hasFailed = false
        guard hasQuery else {
            completer.cancel()
            suggestions = []
            isSearching = false
            return
        }
        isSearching = true
        completer.queryFragment = trimmedQuery
    }

    private func resultsArrived() {
        guard hasQuery else { return }
        isSearching = false
        suggestions = completer.results.prefix(8).enumerated().map { index, completion in
            PlaceSuggestion(id: index, title: completion.title, subtitle: completion.subtitle, completion: completion)
        }
    }

    private func searchFailed() {
        isSearching = false
        suggestions = []
        hasFailed = hasQuery
    }

    // MapKit calls these on the main thread.

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated {
            resultsArrived()
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        MainActor.assumeIsolated {
            searchFailed()
        }
    }
}
