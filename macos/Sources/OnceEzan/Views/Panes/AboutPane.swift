import SwiftUI

/// What the app is, where it comes from, and where its log is.
struct AboutPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let texts = model.texts

        Form {
            Section {
                HStack(spacing: 14) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 56, height: 56)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Önce Ezan")
                            .font(.title2)
                            .fontWeight(.semibold)
                        Text("\(texts.version) \(version)")
                            .foregroundStyle(.secondary)
                    }
                }
                Text(texts.aboutText)
            }
            Section {
                LabeledContent {
                    Button(texts.originalProject, action: model.openOriginalProject)
                } label: {
                    Text(texts.basedOn)
                }
                Text(texts.timesFrom)
                    .foregroundStyle(.secondary)
                Button(texts.openLogFolder, action: model.openLogFolder)
            }
        }
        .formStyle(.grouped)
        .scrollBounceBehavior(.basedOnSize)
    }

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
}
