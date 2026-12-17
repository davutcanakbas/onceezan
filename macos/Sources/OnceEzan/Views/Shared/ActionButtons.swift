import SwiftUI

/// "Try it now" and the skip button, side by side.
struct ActionButtons: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: 8) {
            Button(action: model.preview) {
                Text(model.texts.tryNow)
                    .frame(maxWidth: .infinity)
            }
            Button(action: skipAction) {
                Text(skipTitle)
                    .frame(maxWidth: .infinity)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private var skipTitle: String {
        if model.skipped != nil {
            model.texts.undoSkip
        } else if model.current != nil {
            model.texts.skipThis
        } else {
            model.texts.skipNext
        }
    }

    private func skipAction() {
        if model.skipped != nil {
            model.undoSkip()
        } else {
            model.skip()
        }
    }
}
