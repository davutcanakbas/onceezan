import SwiftUI

/// One duration: its name, and the value between a minus and a plus button.
struct DurationRow: View {
    @Environment(AppModel.self) private var model
    let title: String
    let unit: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        let texts = model.texts

        LabeledContent(title) {
            HStack(spacing: 6) {
                Button(texts.decrease, systemImage: "minus", action: decrease)
                    .disabled(value <= range.lowerBound)
                    .help(texts.decrease)
                Text("\(value) \(unit)")
                    .monospacedDigit()
                    .frame(minWidth: 52)
                Button(texts.increase, systemImage: "plus", action: increase)
                    .disabled(value >= range.upperBound)
                    .help(texts.increase)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
            .buttonRepeatBehavior(.enabled)
        }
        // One adjustable control for VoiceOver, as a stepper is.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value) \(unit)")
        .accessibilityAdjustableAction(adjust)
    }

    private func decrease() {
        value = max(range.lowerBound, value - step)
    }

    private func increase() {
        value = min(range.upperBound, value + step)
    }

    private func adjust(_ direction: AccessibilityAdjustmentDirection) {
        switch direction {
        case .increment: increase()
        case .decrement: decrease()
        @unknown default: break
        }
    }
}
