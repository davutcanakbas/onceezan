import Foundation
import Testing
@testable import OnceEzanCore

struct LanguageTests {
    @Test func theMacsLanguageIsUsedWhenTheAppSpeaksIt() {
        #expect(Language.preferred(among: ["de-DE", "en-US"]) == .de)
        #expect(Language.preferred(among: ["ar_SA"]) == .ar)
        #expect(Language.preferred(among: ["sr-Latn-RS", "tr-TR"]) == .tr)
        #expect(Language.preferred(among: ["ja-JP"]) == .en)
        #expect(Language.preferred(among: []) == .en)
    }

    @Test func theUsersChoiceWins() {
        #expect(Language.resolve("fr", preferred: ["tr-TR"]) == .fr)
        #expect(Language.resolve(nil, preferred: ["tr-TR"]) == .tr)
        #expect(Language.resolve("xx", preferred: ["tr-TR"]) == .tr)
    }

    @Test func onlyArabicReadsFromTheRight() {
        #expect(Language.allCases.filter(\.isRightToLeft) == [.ar])
    }

    @Test(arguments: Language.allCases)
    func everyLanguageNamesTheFivePrayersDifferently(_ language: Language) {
        let names = Prayer.allCases.map(language.texts.prayerName)
        #expect(Set(names).count == 5)
        #expect(names.allSatisfy { !$0.isEmpty })
    }

    @Test(arguments: Language.allCases)
    func sentencesCarryTheirValues(_ language: Language) {
        let texts = language.texts
        #expect(texts.statusNext("X1", "Y2", "13:05").contains("13:05"))
        #expect(texts.statusNext("X1", "Y2", "13:05").contains("X1"))
        #expect(texts.statusCall("Zoom").contains("Zoom"))
        #expect(texts.willSkip("X1").contains("X1"))
        #expect(texts.recommended("Diyanet").contains("Diyanet"))
        #expect(texts.placeSet("Sarajevo").contains("Sarajevo"))
        #expect(texts.inTime("2 h").contains("2 h"))
        #expect(texts.timesSource(method: "MWL", online: true) != texts.timesSource(method: "MWL", online: false))
        #expect(texts.outputCannotFade("HDMI").contains("HDMI"))
        let summary = texts.summary(down: 45, quiet: 7, up: 33)
        #expect(summary.contains("45") && summary.contains("7") && summary.contains("33"))
    }

    @Test func theStatusIsSaidInTheChosenLanguage() throws {
        let time = PlaceTime.turkey
        let moment = try #require(time.date(CivilDay(year: 2026, month: 12, day: 17), hour: 13, minute: 5))
        #expect(Language.tr.texts.line(for: .next(.dhuhr, at: moment, isToday: true), time: time) == "Sonraki: Öğle, bugün 13:05")
        #expect(Language.en.texts.line(for: .next(.dhuhr, at: moment, isToday: false), time: time) == "Next: Dhuhr, tomorrow 13:05")
        #expect(Language.de.texts.line(for: .quiet(.isha), time: time) == "Ischa: Gebetsruf, Ton aus")
        #expect(Language.fr.texts.line(for: .off, time: time) == "Désactivé")
        #expect(Language.ar.texts.line(for: .needsPlace, time: time) == "اختر موقعك")
        #expect(StatusLine.quiet(.asr).isQuiet)
        #expect(!StatusLine.fadingDown(.asr).isQuiet)
    }

    @Test func arabicCountsInItsFourWays() {
        let texts = Language.ar.texts
        #expect(texts.summary(down: 5, quiet: 1, up: 5).contains("دقيقة واحدة"))
        #expect(texts.summary(down: 5, quiet: 2, up: 5).contains("دقيقتين"))
        #expect(texts.summary(down: 5, quiet: 5, up: 5).contains("5 دقائق"))
        #expect(texts.summary(down: 30, quiet: 15, up: 30).contains("15 دقيقة"))
        #expect(texts.summary(down: 30, quiet: 15, up: 30).contains("30 ثانية"))
    }
}
