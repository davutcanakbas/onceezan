import SwiftUI

/// The place in use: its name, country and time zone.
struct CurrentPlaceSection: View {
    @Environment(AppModel.self) private var model
    @Environment(\.locale) private var locale

    var body: some View {
        let texts = model.texts

        Section(texts.selectedPlace) {
            if let place = model.settings.place {
                LabeledContent(texts.location, value: place.label)
                if let country = locale.localizedString(forRegionCode: place.countryCode) {
                    LabeledContent(texts.country, value: country)
                }
                LabeledContent(texts.timeZone, value: zoneText)
            } else {
                Text(texts.notChosenYet)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// "Central European Time (UTC+1)"
    private var zoneText: String {
        let zone = model.placeTime.zone
        let name = zone.localizedName(for: .generic, locale: locale) ?? zone.identifier
        let minutes = zone.secondsFromGMT(for: .now) / 60
        let sign = minutes < 0 ? "−" : "+"
        let hours = abs(minutes) / 60
        let rest = abs(minutes) % 60
        let offset = rest == 0 ? "\(hours)" : "\(hours):\(rest < 10 ? "0" : "")\(rest)"
        return "\(name) (UTC\(sign)\(offset))"
    }
}
