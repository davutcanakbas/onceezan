import SwiftUI

/// Where today's times come from, with a button to fetch them again.
struct TimesSourceLine: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let texts = model.texts

        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(texts.timesSource(method: model.settings.method.name, online: model.timesAreDownloaded))
                if model.placeTime.differsFromMac(at: .now) {
                    Text(texts.timesInPlaceZone)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if model.isRefreshing {
                ProgressView()
                    .controlSize(.small)
            } else {
                Button(texts.refreshTimes, systemImage: "arrow.clockwise", action: model.refreshTimes)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help(texts.refreshTimes)
            }
        }
        .padding(.horizontal, 4)
    }
}
