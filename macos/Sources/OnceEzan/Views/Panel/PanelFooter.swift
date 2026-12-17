import SwiftUI

/// The bottom row of the panel: settings, the window, and quit.
struct PanelFooter: View {
    @Environment(AppModel.self) private var model
    let showsSettings: Bool
    let openSettings: (Pane) -> Void
    let openWindow: () -> Void

    var body: some View {
        let texts = model.texts

        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 14) {
                if !showsSettings {
                    Button(texts.settings, systemImage: "gearshape", action: showSettings)
                }
                Button(texts.openWindow, systemImage: "macwindow", action: openWindow)
                Spacer(minLength: 0)
                Button(texts.quit, systemImage: "power", action: model.quit)
                    .labelStyle(.iconOnly)
                    .help(texts.quit)
            }
            .lineLimit(1)
            .buttonStyle(.borderless)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private func showSettings() {
        openSettings(.location)
    }
}
