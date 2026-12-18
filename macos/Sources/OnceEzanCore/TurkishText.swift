/// Turkish lower-casing and alphabet order (ç after c, ı before i, and so on).
public enum TurkishText {
    private static let order: [Character: Int] = Dictionary(
        uniqueKeysWithValues: "abcçdefgğhıijklmnoöprsştuüvyz".enumerated().map { ($0.element, $0.offset) }
    )

    public static func lowercased(_ text: String) -> String {
        text.replacing("İ", with: "i").replacing("I", with: "ı").lowercased()
    }

    /// A key that sorts names in Turkish alphabet order. Other characters go last.
    public static func sortKey(_ text: String) -> [Int] {
        lowercased(text).map { character in
            order[character] ?? 100 + Int(character.unicodeScalars.first?.value ?? 0)
        }
    }

    public static func precedes(_ first: String, _ second: String) -> Bool {
        sortKey(first).lexicographicallyPrecedes(sortKey(second))
    }
}
