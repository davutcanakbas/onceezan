import SwiftUI

/// Turkey's province and district lists, which work without a connection.
struct TurkeySection: View {
    @Environment(AppModel.self) private var model
    @State private var isExpanded = false

    var body: some View {
        @Bindable var model = model
        let texts = model.texts

        if !model.places.iller.isEmpty {
            Section {
                DisclosureGroup(texts.turkeyDistricts, isExpanded: $isExpanded) {
                    Picker(texts.province, selection: $model.settings.il) {
                        if model.settings.il.isEmpty {
                            Text(texts.choose).tag("")
                        }
                        ForEach(model.places.iller, id: \.self) { il in
                            Text(il).tag(il)
                        }
                    }
                    Picker(texts.district, selection: $model.settings.ilce) {
                        if model.settings.ilce.isEmpty {
                            Text(texts.choose).tag("")
                        }
                        ForEach(model.places.ilceler(of: model.settings.il), id: \.self) { ilce in
                            Text(ilce).tag(ilce)
                        }
                    }
                    .disabled(model.settings.il.isEmpty)
                }
            }
            .onChange(of: model.settings.il) {
                model.ilChanged()
            }
            .onChange(of: model.settings.ilce) {
                model.ilceChanged()
            }
            .onAppear(perform: expandWhenInUse)
            .onChange(of: model.settings.place?.countryCode) {
                expandWhenInUse()
            }
        }
    }

    /// Open from the start for someone in Turkey or reading in Turkish.
    private func expandWhenInUse() {
        isExpanded = !model.settings.il.isEmpty
            || model.settings.place?.countryCode == "TR"
            || (model.settings.place == nil && model.language == .tr)
    }
}
