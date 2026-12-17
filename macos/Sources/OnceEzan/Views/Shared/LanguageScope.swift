import SwiftUI

/// Makes everything inside follow the app's language: date and number formats, and
/// right-to-left layout for Arabic.
struct LanguageScope: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .environment(\.locale, model.language.locale)
            .environment(\.layoutDirection, model.language.isRightToLeft ? .rightToLeft : .leftToRight)
    }
}

extension View {
    func languageScope() -> some View {
        modifier(LanguageScope())
    }
}
