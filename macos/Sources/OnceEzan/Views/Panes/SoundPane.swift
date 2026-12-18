import SwiftUI

/// How long each step takes, and what happens to music and calls.
struct SoundPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let texts = model.texts
        let settings = model.settings

        Form {
            Section {
                DurationRow(
                    title: texts.fadeDownTitle, unit: texts.secondsUnit,
                    value: $model.settings.fadeDownSeconds, range: 5...180, step: 5
                )
                DurationRow(
                    title: texts.quietTitle, unit: texts.minutesUnit,
                    value: $model.settings.quietMinutes, range: 1...30
                )
                DurationRow(
                    title: texts.fadeUpTitle, unit: texts.secondsUnit,
                    value: $model.settings.fadeUpSeconds, range: 5...180, step: 5
                )
            } header: {
                Text(texts.durations)
            } footer: {
                Text(
                    texts.summary(
                        down: settings.fadeDownSeconds, quiet: settings.quietMinutes, up: settings.fadeUpSeconds
                    )
                )
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Section(texts.music) {
                Toggle(isOn: $model.settings.pauseMedia) {
                    Text(texts.pauseMusic)
                    Text(texts.pauseMusicDetail)
                }
                if settings.pauseMedia && !model.canPressKeys {
                    LabeledContent {
                        Button(texts.allow, action: model.requestKeyPermission)
                    } label: {
                        Label(texts.noticePermission, systemImage: "exclamationmark.triangle.fill")
                            .symbolRenderingMode(.multicolor)
                        Text(texts.noticePermissionDetail)
                    }
                }
            }

            Section(texts.calls) {
                Toggle(isOn: $model.settings.respectCalls) {
                    Text(texts.respectCalls)
                    Text(texts.respectCallsDetail)
                }
            }

            Section {
                LabeledContent {
                    Button(texts.tryNow, action: model.preview)
                } label: {
                    Text(texts.tryNow)
                    Text(texts.tryNowDetail)
                }
                if let remark = model.output.remark(texts) {
                    Text(remark)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .scrollBounceBehavior(.basedOnSize)
    }
}
