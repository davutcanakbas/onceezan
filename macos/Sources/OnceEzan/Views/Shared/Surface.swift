import SwiftUI

/// The quiet rounded background shared by the card, the prayer list and the notices.
struct Surface: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.quaternary.opacity(0.45), in: .rect(cornerRadius: 12))
    }
}

extension View {
    func surface() -> some View {
        modifier(Surface())
    }
}
