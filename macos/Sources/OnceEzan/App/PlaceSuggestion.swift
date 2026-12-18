import MapKit

/// One line under the city search field.
struct PlaceSuggestion: Identifiable {
    let id: Int
    /// "Sarajevo"
    let title: String
    /// "Bosnia and Herzegovina"
    let subtitle: String
    let completion: MKLocalSearchCompletion
}
