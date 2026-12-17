import SwiftUI

/// The chosen place and today's date there, with the main switch.
struct TodayHeader: View {
    @Environment(AppModel.self) private var model
    @Environment(\.locale) private var locale

    var body: some View {
        @Bindable var model = model

        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(model.settings.place?.shortLabel ?? "Önce Ezan")
                    .font(.headline)
                    .lineLimit(1)
                TimelineView(.everyMinute) { context in
                    Text(model.settings.located ? dateText(context.date) : model.texts.notChosenYet)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            Toggle(model.texts.activeTitle, isOn: $model.settings.enabled)
                .toggleStyle(.switch)
                .labelsHidden()
                .help(model.texts.activeTitle)
        }
    }

    /// "Thursday 17 December", by the calendar of the chosen place.
    private func dateText(_ date: Date) -> String {
        let style = Date.FormatStyle(locale: locale, timeZone: model.placeTime.zone)
            .weekday(.wide).day().month(.wide)
        return date.formatted(style)
    }
}
