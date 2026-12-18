import SwiftUI

/// "in 2 hr 14 min", kept current minute by minute.
struct CountdownText: View {
    @Environment(AppModel.self) private var model
    @Environment(\.locale) private var locale
    let target: Date

    var body: some View {
        TimelineView(.everyMinute) { context in
            Text(label(at: context.date))
        }
    }

    private func label(at now: Date) -> String {
        let seconds = target.timeIntervalSince(now)
        guard seconds >= 60 else { return model.texts.momentarily }
        // Rounded up, so "in 1 min" stays until the minute is really over.
        let minutes = Int((seconds / 60).rounded(.up))
        let style = Duration.UnitsFormatStyle.units(allowed: [.hours, .minutes], width: .abbreviated).locale(locale)
        return model.texts.inTime(Duration.seconds(minutes * 60).formatted(style))
    }
}
