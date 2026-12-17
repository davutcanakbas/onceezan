import SwiftUI

/// Something the user should know or do, with at most one button.
struct NoticeRow: View {
    let symbol: String
    let text: String
    var detail: String?
    var buttonTitle: String?
    /// One row, the button beside the text and the detail as a tooltip: for the menu-bar panel.
    var isCompact = false
    var action: () -> Void = {}

    var body: some View {
        HStack(alignment: isCompact ? .center : .top, spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(text)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail, !isCompact {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let buttonTitle, !isCompact {
                    Button(buttonTitle, action: action)
                        .controlSize(.small)
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
            if let buttonTitle, isCompact {
                Button(buttonTitle, action: action)
                    .controlSize(.small)
            }
        }
        .font(.callout)
        .padding(.horizontal, 12)
        .padding(.vertical, isCompact ? 9 : 12)
        .surface()
        .help(isCompact ? detail ?? text : text)
    }
}
