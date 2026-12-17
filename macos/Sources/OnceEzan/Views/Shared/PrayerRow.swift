import OnceEzanCore
import SwiftUI

/// One prayer: its name, today's time, and whether the app acts on it.
struct PrayerRow: View {
    let name: String
    let time: String
    /// A remark beside the name, such as "will be skipped".
    var remark: String?
    var isNext = false
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 10) {
            Text(name)
                .fontWeight(isNext ? .semibold : .regular)
            if let remark {
                Text(remark)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(time)
                .monospacedDigit()
                .fontWeight(isNext ? .semibold : .regular)
                .foregroundStyle(isOn ? .primary : .tertiary)
            Toggle(name, isOn: $isOn)
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
                .accessibilityLabel("\(name), \(time)")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxHeight: 50)
    }
}
