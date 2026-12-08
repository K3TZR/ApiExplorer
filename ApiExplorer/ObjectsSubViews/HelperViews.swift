import SwiftUI

// MARK: - Helper Views

public struct ToggleView: View {
  let label: String
  let isOn: Bool
  var onText: String = "Y"
  var offText: String = "N"
  
  public var body: some View {
    HStack(spacing: 5) {
      Text(label)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(isOn ? onText : offText)
        .foregroundStyle(isOn ? .green : .red)
        .monospacedDigit()
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(Text(label))
    .accessibilityValue(Text(isOn ? "On" : "Off"))
  }
}

public struct LabeledView: View {
  let label: String
  let value: String
  var valueColor: Color = .primary
  
  public var body: some View {
    HStack(spacing: 5) {
      Text(label)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(value)
        .foregroundStyle(valueColor)
        .monospacedDigit()
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(Text(label))
    .accessibilityValue(Text(value))
  }
}

