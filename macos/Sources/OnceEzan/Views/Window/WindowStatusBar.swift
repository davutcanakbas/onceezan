import SwiftUI

/// The bottom strip of the window: what is happening, or the answer to the last button.
struct WindowStatusBar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            Text(model.notice.isEmpty ? model.statusText : model.notice)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
        }
        .background(.bar)
    }
}
