import SwiftUI

/// The settings inside the panel: a back button, the page names, and the chosen page.
struct PanelSettings: View {
    @Environment(AppModel.self) private var model
    @Binding var pane: Pane
    let back: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            PaneContent(pane: pane)
                .frame(maxHeight: .infinity)
        }
        // Over the page, not above it: a line that comes and goes must not move anything.
        .overlay(alignment: .bottom) {
            MessageLine()
                .background(.regularMaterial)
        }
    }

    private var header: some View {
        let texts = model.texts

        return VStack(spacing: 10) {
            HStack {
                Button(texts.back, systemImage: "chevron.backward", action: back)
                    .buttonStyle(.borderless)
                Spacer()
                Text(texts.settings)
                    .font(.headline)
            }
            Picker(texts.settings, selection: $pane) {
                ForEach(Pane.settings) { pane in
                    Text(pane.title(texts)).tag(pane)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 4)
    }
}
