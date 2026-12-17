import Foundation
import Testing
@testable import OnceEzanCore

/// The same cases as `tests/test_places.py` in the Windows app, read from the shipped district list.
struct PlacesTests {
    let places: Places

    init() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        places = try Places.load(from: root.appending(path: "Resources/places.json"))
    }

    @Test func coversProvincesAndDistricts() {
        #expect(places.iller.count >= 81)
        #expect(places.districts.count > 900)
    }

    @Test func turkishAlphabetOrder() throws {
        #expect(TurkishText.precedes("Çanakkale", "Denizli"))
        #expect(TurkishText.precedes("Iğdır", "İstanbul"))
        let canakkale = try #require(places.iller.firstIndex(of: "Çanakkale"))
        let denizli = try #require(places.iller.firstIndex(of: "Denizli"))
        #expect(canakkale < denizli)
    }

    @Test func nearestDistrictForKadikoy() {
        let district = places.nearest(latitude: 40.990, longitude: 29.030)
        #expect(district?.il == "İstanbul")
        #expect(district?.ilce == "Kadıköy")
    }

    @Test func findIgnoresLetterCase() {
        #expect(places.find(il: "istanbul", ilce: "kadıköy")?.ilce == "Kadıköy")
        #expect(places.find(il: "İSTANBUL", ilce: "KADIKÖY")?.ilce == "Kadıköy")
        #expect(places.find(il: "İstanbul", ilce: "Yok") == nil)
    }

    @Test func aDistrictIsAPlaceInTurkey() throws {
        let district = try #require(places.find(il: "Edirne", ilce: "Merkez"))
        #expect(district.place.label == "Merkez, Edirne")
        #expect(district.place.shortLabel == "Merkez, Edirne")
        #expect(district.place.countryCode == "TR")
        #expect(district.place.timeZoneID == "Europe/Istanbul")
        #expect(district.place.isValid)
    }

    @Test func aLongRegionIsLeftOutOfTheShortLabel() {
        let sarajevo = Place(
            name: "Sarajevo", region: "Federation of Bosnia and Herzegovina", countryCode: "ba",
            latitude: 43.86, longitude: 18.41, timeZoneID: "Europe/Sarajevo"
        )
        #expect(sarajevo.label == "Sarajevo, Federation of Bosnia and Herzegovina")
        #expect(sarajevo.shortLabel == "Sarajevo")
        #expect(sarajevo.countryCode == "BA")
        let berlin = Place(name: "Berlin", region: "Berlin", countryCode: "DE", latitude: 52.52, longitude: 13.4, timeZoneID: "Europe/Berlin")
        #expect(berlin.label == "Berlin")
    }

    @Test func districtsOfAProvinceAreSorted() {
        let names = places.ilceler(of: "İstanbul")
        #expect(names.contains("Kadıköy"))
        #expect(names == names.sorted(by: TurkishText.precedes))
        #expect(places.ilceler(of: "Yok").isEmpty)
    }
}
