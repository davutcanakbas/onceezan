import SwiftUI

/// The menu-bar symbol: a crescent normally, a crossed speaker during an ezan.
struct MenuBarIcon: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Image(systemName: symbol)
            .accessibilityLabel("Önce Ezan")
    }

    private var symbol: String {
        if model.status.isQuiet {
            "speaker.slash.fill"
        } else if model.settings.enabled {
            "moon.stars.fill"
        } else {
            "moon.stars"
        }
    }
}
