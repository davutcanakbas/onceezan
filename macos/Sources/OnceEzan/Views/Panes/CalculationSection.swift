import OnceEzanCore
import SwiftUI

/// The authority whose method is followed, and the asr school.
struct CalculationSection: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let texts = model.texts

        Section {
            Picker(texts.method, selection: $model.settings.methodID) {
                Text(texts.recommended(model.settings.recommendedMethod.name)).tag(Int?.none)
                Divider()
                ForEach(MethodCatalog.all) { method in
                    Text(method.name).tag(Int?.some(method.id))
                }
            }
            Picker(texts.asrSchool, selection: $model.school) {
                ForEach(AsrSchool.allCases) { school in
                    Text(texts.schoolName(school)).tag(school)
                }
            }
        } header: {
            Text(texts.calculation)
        } footer: {
            Text(texts.methodFootnote)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
