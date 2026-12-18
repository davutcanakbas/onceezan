import SwiftUI

/// The front page of the window: what is next, today's times, and the two buttons.
struct TodayPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                TodayHeader()
                NoticeStack(choosePlace: choosePlace)
                if model.settings.located {
                    NextPrayerCard()
                    PrayerList()
                    TimesSourceLine()
                    ActionButtons()
                }
            }
            .frame(maxWidth: 460)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func choosePlace() {
        model.windowPane = .location
    }
}
