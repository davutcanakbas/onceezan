/// Hours of the day for each solar event, before they are turned into clock text.
struct SolarTimes {
    var fajr: Double
    var sunrise: Double
    var dhuhr: Double
    var asr: Double
    var sunset: Double
    var maghrib: Double
    var isha: Double

    mutating func shiftAll(by hours: Double) {
        fajr += hours
        sunrise += hours
        dhuhr += hours
        asr += hours
        sunset += hours
        maghrib += hours
        isha += hours
    }
}
