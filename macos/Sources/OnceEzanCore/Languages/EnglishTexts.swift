/// English.
struct EnglishTexts: Texts {
    func prayerName(_ prayer: Prayer) -> String {
        switch prayer {
        case .fajr: "Fajr"
        case .dhuhr: "Dhuhr"
        case .asr: "Asr"
        case .maghrib: "Maghrib"
        case .isha: "Isha"
        }
    }

    var today: String { "Today" }
    var location: String { "Location" }
    var sound: String { "Sound" }
    var general: String { "General" }
    var about: String { "About" }
    var settings: String { "Settings" }
    var openWindow: String { "Open in Window" }
    var quit: String { "Quit" }
    var back: String { "Back" }

    var nextAdhan: String { "Next adhan" }
    var adhanNow: String { "Adhan time" }
    var soundIsOff: String { "Sound is off" }
    func inTime(_ duration: String) -> String { "in \(duration)" }
    var momentarily: String { "in a moment" }
    var todayWord: String { "today" }
    var tomorrowWord: String { "tomorrow" }
    func timeline(down: String, quiet: String, back: String) -> String {
        "\(down) sound fades · \(quiet) adhan · \(back) sound returns"
    }
    var tryNow: String { "Try It Now" }
    var skipNext: String { "Skip Next" }
    var skipThis: String { "Skip This One" }
    var undoSkip: String { "Undo Skip" }
    var willBeSkipped: String { "will be skipped" }
    var refreshTimes: String { "Update Times" }
    func timesSource(method: String, online: Bool) -> String {
        "\(method) · \(online ? "from the internet" : "calculated on this Mac")"
    }
    var timesInPlaceZone: String { "Times are in the chosen place's local time." }
    var active: String { "On" }

    var statusStarting: String { "Starting" }
    var statusNeedsPlace: String { "Choose your location" }
    var statusOff: String { "Off" }
    func statusFadingDown(_ prayer: String) -> String { "\(prayer): sound fading" }
    func statusQuiet(_ prayer: String) -> String { "\(prayer): adhan time, sound off" }
    var statusRestoring: String { "Sound returning" }
    func statusCall(_ app: String) -> String { "Call in progress (\(app)). Sound left alone." }
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String { "Next: \(prayer), \(day) \(time)" }
    var statusNoneLeft: String { "No adhan selected" }

    var previewFull: String { "Test: the sound will fade, the music will pause, then both come back." }
    var previewVolumeOnly: String { "Test: the sound will fade, then come back." }
    var previewBusy: String { "It is adhan time now. You can try when it ends." }
    var skippedThis: String { "This adhan was skipped; the sound is coming back." }
    func willSkip(_ prayer: String) -> String { "The \(prayer) adhan will be skipped." }
    var skipUndone: String { "Skip undone." }
    var nothingToSkip: String { "There is no adhan to skip." }
    var choosePlaceFirst: String { "Choose a location first." }
    var refreshing: String { "Updating times…" }
    var refreshed: String { "Times updated." }
    var offline: String { "Could not connect. Times were calculated on this Mac." }
    var waitingForLocation: String { "Waiting for location…" }
    var locationDenied: String { "Location access was not allowed. You can search for a city." }
    var locationUnavailable: String { "Location not available. You can search for a city." }
    func placeSet(_ label: String) -> String { "Location: \(label)" }
    var grantHint: String { "In System Settings → Privacy & Security → Accessibility, turn on Önce Ezan." }
    var granted: String { "Allowed. Music will pause at the adhan." }
    var settingsNotSaved: String { "Settings could not be saved." }
    func loginItemFailed(_ reason: String) -> String { "Could not set open at login: \(reason)" }
    var searchFailed: String { "Search failed. Check your internet connection." }

    var noticeNoPlace: String { "Choose your location to see the times." }
    var choosePlace: String { "Choose Location" }
    var noticePermission: String { "Pausing music needs a macOS permission." }
    var noticePermissionDetail: String { "Without it, only the sound is turned off." }
    var allow: String { "Allow…" }
    func outputCannotFade(_ device: String) -> String {
        "\(device): the volume cannot fade here, so the sound is switched off at the adhan."
    }
    func outputFixed(_ device: String) -> String { "\(device): this output's volume cannot be changed from here." }
    var noOutput: String { "No sound output found." }

    var selectedPlace: String { "Chosen location" }
    var notChosenYet: String { "Not chosen yet" }
    var country: String { "Country" }
    var timeZone: String { "Time zone" }
    var searchCity: String { "Search for a city" }
    var searchPrompt: String { "City or town name" }
    var searching: String { "Searching…" }
    var noResults: String { "No results" }
    var useMyLocation: String { "Use My Location" }
    var locationPrivacy: String { "Your location is only used to pick the place you are in." }
    var turkeyDistricts: String { "Turkey: province and district" }
    var province: String { "Province" }
    var district: String { "District" }
    var choose: String { "Choose" }
    var calculation: String { "Calculation" }
    var method: String { "Method" }
    func recommended(_ name: String) -> String { "Recommended (\(name))" }
    var asrSchool: String { "Asr calculation" }
    var schoolStandard: String { "Standard (Shafi, Maliki, Hanbali)" }
    var schoolHanafi: String { "Hanafi" }
    var methodFootnote: String {
        "The recommended method is the one closest to the country's official timetable. "
            + "If it differs from your mosque's times, change it here."
    }

    var durations: String { "Durations" }
    var fadeDownTitle: String { "Sound fades before the adhan" }
    var quietTitle: String { "Stays quiet" }
    var fadeUpTitle: String { "Sound comes back" }
    var secondsUnit: String { "s" }
    var minutesUnit: String { "min" }
    var decrease: String { "Decrease" }
    var increase: String { "Increase" }
    var music: String { "Music" }
    var pauseMusic: String { "Pause music at the adhan" }
    var pauseMusicDetail: String { "It resumes where it stopped." }
    var calls: String { "Calls" }
    var respectCalls: String { "Leave calls alone" }
    var respectCallsDetail: String { "While an app is using the microphone, the sound is not turned down." }
    var tryNowDetail: String { "Shows in 15 seconds what will happen." }
    func summary(down: Int, quiet: Int, up: Int) -> String {
        "The sound fades \(down) seconds before the adhan. At the adhan it goes off and the music pauses. "
            + "After \(quiet) \(quiet == 1 ? "minute" : "minutes") it comes back over \(up) seconds."
    }

    var language: String { "Language" }
    var systemLanguage: String { "System language" }
    var launchAtLogin: String { "Open at login" }
    var showMenuBarIcon: String { "Show in menu bar" }
    var showMenuBarIconDetail: String { "When off, open the app from your Applications folder." }
    var activeTitle: String { "Turn the sound down at adhans" }
    var activeDetail: String { "When off, the app changes nothing." }

    var version: String { "Version" }
    var aboutText: String {
        "Turns the Mac's sound down and pauses the music during the adhan, then brings both back."
    }
    var basedOn: String { "The Mac version of Önce Ezan, first written for Windows and Android." }
    var timesFrom: String { "Times: Aladhan (aladhan.com)" }
    var openLogFolder: String { "Open Log Folder" }
    var originalProject: String { "Original project" }
}
