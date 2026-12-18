import Foundation

/// The languages the app speaks.
public enum Language: String, CaseIterable, Sendable, Identifiable {
    case tr, en, ar, de, fr

    public var id: String { rawValue }

    /// The language's own name, shown in the language list whatever language is in use.
    public var nativeName: String {
        switch self {
        case .tr: "Türkçe"
        case .en: "English"
        case .ar: "العربية"
        case .de: "Deutsch"
        case .fr: "Français"
        }
    }

    public var isRightToLeft: Bool { self == .ar }

    public var texts: any Texts {
        switch self {
        case .tr: TurkishTexts()
        case .en: EnglishTexts()
        case .ar: ArabicTexts()
        case .de: GermanTexts()
        case .fr: FrenchTexts()
        }
    }

    /// For dates, durations and country names. Arabic keeps Western digits, to match the clock times.
    public var locale: Locale {
        Locale(identifier: self == .ar ? "ar@numbers=latn" : rawValue)
    }

    /// The first of the Mac's preferred languages that the app speaks; English otherwise.
    public static func preferred(among identifiers: [String]) -> Language {
        for identifier in identifiers {
            let code = identifier.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map { $0.lowercased() }
            if let language = code.flatMap(Language.init(rawValue:)) {
                return language
            }
        }
        return .en
    }

    /// The user's choice from the settings, or the Mac's own language.
    public static func resolve(_ stored: String?, preferred identifiers: [String]) -> Language {
        stored.flatMap(Language.init(rawValue:)) ?? preferred(among: identifiers)
    }
}
