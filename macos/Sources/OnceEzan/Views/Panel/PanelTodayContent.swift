import SwiftUI

/// What the panel's front page shows under its header.
struct PanelTodayContent: View {
    @Environment(AppModel.self) private var model
    let choosePlace: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            NoticeStack(isCompact: true, choosePlace: choosePlace)
            if model.settings.located {
                NextPrayerCard()
                PrayerList()
                PanelStatusLine()
                ActionButtons()
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }
}
