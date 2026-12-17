import SwiftUI

/// The page that belongs to a name. The window and the menu-bar panel show the same pages.
struct PaneContent: View {
    let pane: Pane

    var body: some View {
        switch pane {
        case .today: TodayPane()
        case .location: LocationPane()
        case .sound: SoundPane()
        case .general: GeneralPane()
        case .about: AboutPane()
        }
    }
}
