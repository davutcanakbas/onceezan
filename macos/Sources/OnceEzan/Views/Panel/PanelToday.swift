import SwiftUI

/// The panel's front page: the place, what is next, today's times.
struct PanelToday: View {
    let openSettings: (Pane) -> Void
    /// The height left under the header.
    @State private var room: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            TodayHeader()
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 12)
            // The panel has one size. The content fills the room it has, the list taking what
            // is spare; with more notices than fit, the page scrolls instead of growing.
            ScrollView {
                AtLeastHeight(minHeight: room) {
                    PanelTodayContent(choosePlace: choosePlace)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { height in
                room = height
            }
        }
    }

    private func choosePlace() {
        openSettings(.location)
    }
}
