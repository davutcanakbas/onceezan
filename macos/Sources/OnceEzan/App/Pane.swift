import OnceEzanCore

/// The pages of the app, the same in the window's sidebar and in the menu-bar panel.
nonisolated enum Pane: String, CaseIterable, Identifiable, Sendable {
    case today, location, sound, general, about

    var id: String { rawValue }

    /// The pages that hold settings; "today" is the front page.
    static let settings: [Pane] = [.location, .sound, .general, .about]

    var symbol: String {
        switch self {
        case .today: "sun.horizon"
        case .location: "mappin.and.ellipse"
        case .sound: "speaker.wave.2"
        case .general: "gearshape"
        case .about: "info.circle"
        }
    }

    func title(_ texts: any Texts) -> String {
        switch self {
        case .today: texts.today
        case .location: texts.location
        case .sound: texts.sound
        case .general: texts.general
        case .about: texts.about
        }
    }
}
