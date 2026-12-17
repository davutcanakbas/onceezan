import OnceEzanCore
import SwiftUI

/// Today's five times, each with its own switch.
struct PrayerList: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let today = model.placeTime.day(of: .now)

        VStack(spacing: 0) {
            ForEach(Prayer.allCases) { prayer in
                PrayerRow(
                    name: model.texts.prayerName(prayer),
                    time: model.todayTimes[prayer.rawValue] ?? "--:--",
                    remark: model.skipped.map { $0.prayer == prayer && $0.day == today } == true
                        ? model.texts.willBeSkipped : nil,
                    isNext: model.upcoming.map { $0.prayer == prayer && $0.day == today } == true,
                    isOn: $model.settings.prayers[prayer]
                )
                if prayer != Prayer.allCases.last {
                    Divider()
                        .padding(.leading, 14)
                }
            }
        }
        .surface()
    }
}
