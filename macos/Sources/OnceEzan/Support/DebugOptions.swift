import OnceEzanCore

/// Launch arguments for trying the app without waiting for a real ezan.
///
///     --show                        open the main window at launch
///     --no-window                   stay in the menu bar at launch, as after a login
///     --pane <name>                 the page to start on: today, location, sound, general, about
///     --lang <code>                 speak tr, en, ar, de or fr, whatever the settings say
///     --search <text>               type this into the city search at launch
///     --choose-first                with --search: take the first city found, as a click would
///     --hide-symbol-after <s>       switch "show in menu bar" off after <s> seconds
///     --key-permission on|off       show the app as allowed, or not allowed, to press the play/pause key
///     --say <text>                  show this as the answer to a button, as long as the app runs
///     --preview                     run "try it now" two seconds after launch
///     --test-window <in> <quiet>    a pretend ezan: sound starts going down in <in> seconds, quiet for <quiet> seconds
///     --snapshot <file.png>         save a picture of the main window, then quit
///     --snapshot-panel <file.png>   save a picture of the menu-bar panel, then quit
///     --panel-settings              the panel in the picture shows its settings (with --pane)
///     --snapshot-height <points>    make the window that tall for the picture
///     --snapshot-after <s>          take the picture after <s> seconds instead of three
///     --sound-report                print what the app can see and set on this Mac, then quit
nonisolated struct DebugOptions: Sendable {
    var showWindow = false
    var staysInMenuBar = false
    var pane: Pane?
    var language: Language?
    var searchText: String?
    var choosesFirstResult = false
    var hidesSymbolAfter: Double?
    var keyPermission: Bool?
    var message: String?
    var previewAtLaunch = false
    var testWindowStartsIn: Double?
    var testWindowQuietSeconds = 10.0
    var snapshotPath: String?
    var panelSnapshotPath: String?
    var panelShowsSettings = false
    var snapshotHeight: Double?
    var snapshotDelay = 3.0
    var soundReport = false

    init(arguments: [String]) {
        var index = 1
        while index < arguments.count {
            let hasValue = index + 1 < arguments.count
            switch arguments[index] {
            case "--show":
                showWindow = true
            case "--no-window":
                staysInMenuBar = true
            case "--preview":
                previewAtLaunch = true
            case "--sound-report":
                soundReport = true
            case "--panel-settings":
                panelShowsSettings = true
            case "--choose-first":
                choosesFirstResult = true
            case "--key-permission" where hasValue:
                keyPermission = arguments[index + 1] == "on"
                index += 1
            case "--say" where hasValue:
                message = arguments[index + 1]
                index += 1
            case "--hide-symbol-after" where hasValue:
                hidesSymbolAfter = Double(arguments[index + 1])
                index += 1
            case "--pane" where hasValue:
                pane = Pane(rawValue: arguments[index + 1])
                index += 1
            case "--lang" where hasValue:
                language = Language(rawValue: arguments[index + 1])
                index += 1
            case "--search" where hasValue:
                searchText = arguments[index + 1]
                index += 1
            case "--snapshot" where hasValue:
                snapshotPath = arguments[index + 1]
                showWindow = true
                index += 1
            case "--snapshot-panel" where hasValue:
                panelSnapshotPath = arguments[index + 1]
                index += 1
            case "--snapshot-height" where hasValue:
                snapshotHeight = Double(arguments[index + 1])
                index += 1
            case "--snapshot-after" where hasValue:
                snapshotDelay = Double(arguments[index + 1]) ?? 3
                index += 1
            case "--test-window" where index + 2 < arguments.count:
                testWindowStartsIn = Double(arguments[index + 1])
                testWindowQuietSeconds = Double(arguments[index + 2]) ?? 10
                index += 2
            default:
                break
            }
            index += 1
        }
    }
}
