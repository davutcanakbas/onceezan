import SwiftUI

/// City search for any country, and "use my location".
struct CitySearchSection: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var search = model.search
        let texts = model.texts

        Section {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField(texts.searchCity, text: $search.query, prompt: Text(texts.searchCity))
                    .textFieldStyle(.plain)
                    .labelsHidden()
                    .autocorrectionDisabled()
                if search.isSearching || search.isResolving {
                    ProgressView()
                        .controlSize(.small)
                }
            }
            if search.hasQuery {
                if search.hasFailed {
                    Text(texts.searchFailed)
                        .foregroundStyle(.secondary)
                } else if search.suggestions.isEmpty {
                    Text(search.isSearching ? texts.searching : texts.noResults)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(search.suggestions) { suggestion in
                        SuggestionRow(suggestion: suggestion)
                    }
                }
            }
            LabeledContent {
                Button(texts.useMyLocation, systemImage: "location", action: model.locate)
                    .disabled(model.isLocating)
            } label: {
                Text(texts.locationPrivacy)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
