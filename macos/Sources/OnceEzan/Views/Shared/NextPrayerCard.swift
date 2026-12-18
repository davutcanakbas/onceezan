import OnceEzanCore
import SwiftUI

/// The ezan that matters now: the one in progress, or the next one with a countdown.
struct NextPrayerCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let current = model.current {
                content(for: current, isCurrent: true)
            } else if let upcoming = model.upcoming {
                content(for: upcoming, isCurrent: false)
            } else {
                Text(model.statusText)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .surface()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func content(for window: QuietWindow, isCurrent: Bool) -> some View {
        let texts = model.texts
        let time = model.placeTime
        Text(isCurrent ? texts.adhanNow : texts.nextAdhan)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        HStack(alignment: .firstTextBaseline) {
            Text(texts.prayerName(window.prayer))
            Spacer()
            Text(time.clock(window.quietStart))
                .monospacedDigit()
        }
        .font(.title)
        .fontWeight(.semibold)
        if isCurrent {
            Label(model.statusText, systemImage: model.status.isQuiet ? "speaker.slash.fill" : "speaker.wave.1.fill")
                .foregroundStyle(.secondary)
        } else {
            HStack(spacing: 4) {
                CountdownText(target: window.quietStart)
                if time.day(of: window.quietStart) != time.day(of: .now) {
                    Text("· \(texts.tomorrowWord)")
                }
            }
            .foregroundStyle(.secondary)
        }
        Text(
            texts.timeline(
                down: clock(window.fadeStart), quiet: clock(window.quietStart), back: clock(window.quietEnd)
            )
        )
        .font(.caption)
        .foregroundStyle(.tertiary)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Seconds are shown only when the moment is not on a full minute.
    private func clock(_ date: Date) -> String {
        let time = model.placeTime
        return time.clock(date, seconds: time.calendar.component(.second, from: date) != 0)
    }
}
