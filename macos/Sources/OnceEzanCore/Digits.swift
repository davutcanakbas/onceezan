/// Numbers written the same way in every language.
enum Digits {
    /// Zero-padded Western digits, whatever the Mac's language is.
    static func pad(_ number: Int, _ width: Int) -> String {
        let digits = String(number)
        return String(repeating: "0", count: max(0, width - digits.count)) + digits
    }
}
