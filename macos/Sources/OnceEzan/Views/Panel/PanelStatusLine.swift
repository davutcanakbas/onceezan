import SwiftUI

/// The line between the list and the buttons: where the times come from or, for a few seconds,
/// the answer to the last button. Two lines tall in both cases, so the page does not move.
struct PanelStatusLine: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if model.notice.isEmpty {
                TimesSourceLine()
            } else {
                Text(model.notice)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .help(model.notice)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
            }
        }
        .frame(minHeight: 30)
    }
}
