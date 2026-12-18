import OnceEzanCore
import SwiftUI

/// The language, and how the app lives on the Mac.
struct GeneralPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let texts = model.texts

        Form {
            Section {
                Picker(texts.language, selection: $model.settings.language) {
                    Text(texts.systemLanguage).tag(String?.none)
                    Divider()
                    ForEach(Language.allCases) { language in
                        Text(language.nativeName).tag(String?.some(language.rawValue))
                    }
                }
            }
            Section {
                Toggle(isOn: $model.settings.enabled) {
                    Text(texts.activeTitle)
                    Text(texts.activeDetail)
                }
                Toggle(texts.launchAtLogin, isOn: $model.settings.launchAtLogin)
                Toggle(isOn: $model.settings.showsMenuBarIcon) {
                    Text(texts.showMenuBarIcon)
                    Text(texts.showMenuBarIconDetail)
                }
            }
        }
        .formStyle(.grouped)
        .scrollBounceBehavior(.basedOnSize)
    }
}
