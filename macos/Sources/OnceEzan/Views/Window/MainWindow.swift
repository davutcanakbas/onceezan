import SwiftUI

/// The app as a window: the pages in a sidebar, the chosen page beside it.
struct MainWindow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let texts = model.texts

        NavigationSplitView {
            List(Pane.allCases, selection: $model.windowPane) { pane in
                Label(pane.title(texts), systemImage: pane.symbol)
                    .tag(pane)
            }
            .navigationSplitViewColumnWidth(min: 170, ideal: 190, max: 240)
        } detail: {
            PaneContent(pane: model.windowPane)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    WindowStatusBar()
                }
                .navigationTitle(model.windowPane.title(texts))
        }
        .onAppear(perform: model.refresh)
    }
}
