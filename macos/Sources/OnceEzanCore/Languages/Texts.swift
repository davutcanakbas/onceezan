import Foundation

/// Every sentence the app shows, in one language.
///
/// Each language is one type that fulfils this list, so the compiler refuses a
/// language that misses a sentence. The app's name, "Önce Ezan", is never translated.
public protocol Texts: Sendable {
    func prayerName(_ prayer: Prayer) -> String

    // Places in the app
    var today: String { get }
    var location: String { get }
    var sound: String { get }
    var general: String { get }
    var about: String { get }
    var settings: String { get }
    var openWindow: String { get }
    var quit: String { get }
    var back: String { get }

    // Today
    var nextAdhan: String { get }
    var adhanNow: String { get }
    var soundIsOff: String { get }
    /// "2 sa 14 dk sonra"
    func inTime(_ duration: String) -> String
    var momentarily: String { get }
    var todayWord: String { get }
    var tomorrowWord: String { get }
    func timeline(down: String, quiet: String, back: String) -> String
    var tryNow: String { get }
    var skipNext: String { get }
    var skipThis: String { get }
    var undoSkip: String { get }
    var willBeSkipped: String { get }
    var refreshTimes: String { get }
    func timesSource(method: String, online: Bool) -> String
    var timesInPlaceZone: String { get }
    var active: String { get }

    // Status
    var statusStarting: String { get }
    var statusNeedsPlace: String { get }
    var statusOff: String { get }
    func statusFadingDown(_ prayer: String) -> String
    func statusQuiet(_ prayer: String) -> String
    var statusRestoring: String { get }
    func statusCall(_ app: String) -> String
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String
    var statusNoneLeft: String { get }

    // Answers to a button
    var previewFull: String { get }
    var previewVolumeOnly: String { get }
    var previewBusy: String { get }
    var skippedThis: String { get }
    func willSkip(_ prayer: String) -> String
    var skipUndone: String { get }
    var nothingToSkip: String { get }
    var choosePlaceFirst: String { get }
    var refreshing: String { get }
    var refreshed: String { get }
    var offline: String { get }
    var waitingForLocation: String { get }
    var locationDenied: String { get }
    var locationUnavailable: String { get }
    func placeSet(_ label: String) -> String
    var grantHint: String { get }
    var granted: String { get }
    var settingsNotSaved: String { get }
    func loginItemFailed(_ reason: String) -> String
    var searchFailed: String { get }

    // Things the user should know or do
    var noticeNoPlace: String { get }
    var choosePlace: String { get }
    var noticePermission: String { get }
    var noticePermissionDetail: String { get }
    var allow: String { get }
    func outputCannotFade(_ device: String) -> String
    func outputFixed(_ device: String) -> String
    var noOutput: String { get }

    // Location
    var selectedPlace: String { get }
    var notChosenYet: String { get }
    var country: String { get }
    var timeZone: String { get }
    var searchCity: String { get }
    var searchPrompt: String { get }
    var searching: String { get }
    var noResults: String { get }
    var useMyLocation: String { get }
    var locationPrivacy: String { get }
    var turkeyDistricts: String { get }
    var province: String { get }
    var district: String { get }
    var choose: String { get }
    var calculation: String { get }
    var method: String { get }
    func recommended(_ name: String) -> String
    var asrSchool: String { get }
    var schoolStandard: String { get }
    var schoolHanafi: String { get }
    var methodFootnote: String { get }

    // Sound
    var durations: String { get }
    var fadeDownTitle: String { get }
    var quietTitle: String { get }
    var fadeUpTitle: String { get }
    var secondsUnit: String { get }
    var minutesUnit: String { get }
    var decrease: String { get }
    var increase: String { get }
    var music: String { get }
    var pauseMusic: String { get }
    var pauseMusicDetail: String { get }
    var calls: String { get }
    var respectCalls: String { get }
    var respectCallsDetail: String { get }
    var tryNowDetail: String { get }
    func summary(down: Int, quiet: Int, up: Int) -> String

    // General
    var language: String { get }
    var systemLanguage: String { get }
    var launchAtLogin: String { get }
    var showMenuBarIcon: String { get }
    var showMenuBarIconDetail: String { get }
    var activeTitle: String { get }
    var activeDetail: String { get }

    // About
    var version: String { get }
    var aboutText: String { get }
    var basedOn: String { get }
    var timesFrom: String { get }
    var openLogFolder: String { get }
    var originalProject: String { get }
}

extension Texts {
    /// The status in words. Clock times are the chosen place's.
    public func line(for status: StatusLine, time: PlaceTime) -> String {
        switch status {
        case .starting: statusStarting
        case .needsPlace: statusNeedsPlace
        case .off: statusOff
        case .fadingDown(let prayer): statusFadingDown(prayerName(prayer))
        case .quiet(let prayer): statusQuiet(prayerName(prayer))
        case .restoring: statusRestoring
        case .call(let app): statusCall(app)
        case .next(let prayer, let moment, let isToday):
            statusNext(prayerName(prayer), isToday ? todayWord : tomorrowWord, time.clock(moment))
        case .noneLeft: statusNoneLeft
        }
    }

    public func schoolName(_ school: AsrSchool) -> String {
        school == .hanafi ? schoolHanafi : schoolStandard
    }
}
