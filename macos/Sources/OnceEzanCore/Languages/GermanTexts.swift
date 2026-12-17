/// Deutsch.
struct GermanTexts: Texts {
    func prayerName(_ prayer: Prayer) -> String {
        switch prayer {
        case .fajr: "Fadschr"
        case .dhuhr: "Dhuhr"
        case .asr: "Asr"
        case .maghrib: "Maghrib"
        case .isha: "Ischa"
        }
    }

    var today: String { "Heute" }
    var location: String { "Ort" }
    var sound: String { "Ton" }
    var general: String { "Allgemein" }
    var about: String { "Über" }
    var settings: String { "Einstellungen" }
    var openWindow: String { "Im Fenster öffnen" }
    var quit: String { "Beenden" }
    var back: String { "Zurück" }

    var nextAdhan: String { "Nächster Gebetsruf" }
    var adhanNow: String { "Gebetsruf" }
    var soundIsOff: String { "Ton ist aus" }
    func inTime(_ duration: String) -> String { "in \(duration)" }
    var momentarily: String { "gleich" }
    var todayWord: String { "heute" }
    var tomorrowWord: String { "morgen" }
    func timeline(down: String, quiet: String, back: String) -> String {
        "\(down) leiser · \(quiet) Gebetsruf · \(back) wieder laut"
    }
    var tryNow: String { "Jetzt testen" }
    var skipNext: String { "Nächsten überspringen" }
    var skipThis: String { "Diesen überspringen" }
    var undoSkip: String { "Überspringen aufheben" }
    var willBeSkipped: String { "wird übersprungen" }
    var refreshTimes: String { "Zeiten aktualisieren" }
    func timesSource(method: String, online: Bool) -> String {
        "\(method) · \(online ? "aus dem Internet" : "auf diesem Mac berechnet")"
    }
    var timesInPlaceZone: String { "Zeiten in der Ortszeit des gewählten Ortes." }
    var active: String { "Aktiv" }

    var statusStarting: String { "Wird gestartet" }
    var statusNeedsPlace: String { "Ort wählen" }
    var statusOff: String { "Aus" }
    func statusFadingDown(_ prayer: String) -> String { "\(prayer): Ton wird leiser" }
    func statusQuiet(_ prayer: String) -> String { "\(prayer): Gebetsruf, Ton aus" }
    var statusRestoring: String { "Ton kehrt zurück" }
    func statusCall(_ app: String) -> String { "Anruf aktiv (\(app)). Ton unverändert." }
    func statusNext(_ prayer: String, _ day: String, _ time: String) -> String { "Nächster: \(prayer), \(day) \(time)" }
    var statusNoneLeft: String { "Kein Gebetsruf ausgewählt" }

    var previewFull: String { "Test: Der Ton wird leiser, die Musik hält an, dann kommt beides zurück." }
    var previewVolumeOnly: String { "Test: Der Ton wird leiser und kommt dann zurück." }
    var previewBusy: String { "Gerade ist Gebetsruf. Danach kannst du testen." }
    var skippedThis: String { "Dieser Gebetsruf wurde übersprungen, der Ton kehrt zurück." }
    func willSkip(_ prayer: String) -> String { "Der Gebetsruf \(prayer) wird übersprungen." }
    var skipUndone: String { "Überspringen widerrufen." }
    var nothingToSkip: String { "Kein Gebetsruf zum Überspringen." }
    var choosePlaceFirst: String { "Wähle zuerst einen Ort." }
    var refreshing: String { "Zeiten werden aktualisiert …" }
    var refreshed: String { "Zeiten aktualisiert." }
    var offline: String { "Keine Verbindung. Die Zeiten wurden auf diesem Mac berechnet." }
    var waitingForLocation: String { "Warte auf den Standort …" }
    var locationDenied: String { "Standortzugriff nicht erlaubt. Du kannst nach einer Stadt suchen." }
    var locationUnavailable: String { "Standort nicht verfügbar. Du kannst nach einer Stadt suchen." }
    func placeSet(_ label: String) -> String { "Ort: \(label)" }
    var grantHint: String {
        "Aktiviere Önce Ezan unter Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen."
    }
    var granted: String { "Erlaubt. Die Musik hält beim Gebetsruf an." }
    var settingsNotSaved: String { "Die Einstellungen konnten nicht gesichert werden." }
    func loginItemFailed(_ reason: String) -> String {
        "Öffnen bei der Anmeldung konnte nicht eingestellt werden: \(reason)"
    }
    var searchFailed: String { "Suche fehlgeschlagen. Prüfe deine Internetverbindung." }

    var noticeNoPlace: String { "Wähle deinen Ort, um die Zeiten zu sehen." }
    var choosePlace: String { "Ort wählen" }
    var noticePermission: String { "Zum Anhalten der Musik ist eine macOS-Erlaubnis nötig." }
    var noticePermissionDetail: String { "Ohne sie wird nur der Ton ausgeschaltet." }
    var allow: String { "Erlauben …" }
    func outputCannotFade(_ device: String) -> String {
        "\(device): Die Lautstärke lässt sich hier nicht ausblenden, der Ton wird beim Gebetsruf ausgeschaltet."
    }
    func outputFixed(_ device: String) -> String {
        "\(device): Die Lautstärke dieses Ausgangs lässt sich hier nicht ändern."
    }
    var noOutput: String { "Kein Tonausgang gefunden." }

    var selectedPlace: String { "Gewählter Ort" }
    var notChosenYet: String { "Noch nicht gewählt" }
    var country: String { "Land" }
    var timeZone: String { "Zeitzone" }
    var searchCity: String { "Stadt suchen" }
    var searchPrompt: String { "Name der Stadt oder des Ortes" }
    var searching: String { "Suche …" }
    var noResults: String { "Keine Treffer" }
    var useMyLocation: String { "Meinen Standort verwenden" }
    var locationPrivacy: String { "Dein Standort wird nur verwendet, um deinen Ort zu wählen." }
    var turkeyDistricts: String { "Türkei: Provinz und Bezirk" }
    var province: String { "Provinz" }
    var district: String { "Bezirk" }
    var choose: String { "Wählen" }
    var calculation: String { "Berechnung" }
    var method: String { "Methode" }
    func recommended(_ name: String) -> String { "Empfohlen (\(name))" }
    var asrSchool: String { "Asr-Berechnung" }
    var schoolStandard: String { "Standard (Schafi, Maliki, Hanbali)" }
    var schoolHanafi: String { "Hanafi" }
    var methodFootnote: String {
        "Die empfohlene Methode kommt dem offiziellen Kalender des Landes am nächsten. "
            + "Weicht sie von den Zeiten deiner Moschee ab, ändere sie hier."
    }

    var durations: String { "Dauer" }
    var fadeDownTitle: String { "Ton wird vor dem Gebetsruf leiser" }
    var quietTitle: String { "Bleibt still" }
    var fadeUpTitle: String { "Ton kehrt zurück" }
    var secondsUnit: String { "s" }
    var minutesUnit: String { "Min." }
    var decrease: String { "Verringern" }
    var increase: String { "Erhöhen" }
    var music: String { "Musik" }
    var pauseMusic: String { "Musik beim Gebetsruf anhalten" }
    var pauseMusicDetail: String { "Danach läuft sie an derselben Stelle weiter." }
    var calls: String { "Anrufe" }
    var respectCalls: String { "Bei Anrufen nichts ändern" }
    var respectCallsDetail: String { "Solange eine App das Mikrofon verwendet, wird der Ton nicht leiser gestellt." }
    var tryNowDetail: String { "Zeigt in 15 Sekunden, was passieren wird." }
    func summary(down: Int, quiet: Int, up: Int) -> String {
        "Der Ton wird \(down) Sekunden vor dem Gebetsruf leiser. Beim Gebetsruf geht er aus und die Musik hält an. "
            + "Nach \(quiet) \(quiet == 1 ? "Minute" : "Minuten") kommt er innerhalb von \(up) Sekunden zurück."
    }

    var language: String { "Sprache" }
    var systemLanguage: String { "Systemsprache" }
    var launchAtLogin: String { "Bei der Anmeldung öffnen" }
    var showMenuBarIcon: String { "In der Menüleiste anzeigen" }
    var showMenuBarIconDetail: String { "Wenn aus, öffnest du die App über den Ordner „Programme“." }
    var activeTitle: String { "Ton bei Gebetsrufen leiser stellen" }
    var activeDetail: String { "Wenn aus, ändert die App nichts." }

    var version: String { "Version" }
    var aboutText: String {
        "Stellt den Ton des Mac während des Gebetsrufs leise und hält die Musik an; danach kommt beides zurück."
    }
    var basedOn: String { "Die Mac-Version von Önce Ezan, zuerst für Windows und Android geschrieben." }
    var timesFrom: String { "Zeiten: Aladhan (aladhan.com)" }
    var openLogFolder: String { "Protokollordner öffnen" }
    var originalProject: String { "Ursprüngliches Projekt" }
}
