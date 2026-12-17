import SwiftUI

/// One city under the search field. A click makes it the place in use.
struct SuggestionRow: View {
    @Environment(AppModel.self) private var model
    let suggestion: PlaceSuggestion

    var body: some View {
        Button(action: choose) {
            HStack(spacing: 8) {
                Image(systemName: "mappin")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(suggestion.title)
                    if !suggestion.subtitle.isEmpty {
                        Text(suggestion.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(model.search.isResolving)
    }

    private func choose() {
        model.choose(suggestion)
    }
}
