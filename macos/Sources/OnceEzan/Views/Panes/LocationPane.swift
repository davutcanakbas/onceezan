import SwiftUI

/// Where the user is, and how the times are worked out there.
struct LocationPane: View {
    var body: some View {
        Form {
            CurrentPlaceSection()
            CitySearchSection()
            TurkeySection()
            CalculationSection()
        }
        .formStyle(.grouped)
        .scrollBounceBehavior(.basedOnSize)
    }
}
