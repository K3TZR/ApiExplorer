import SwiftUI
import ApiPackage

struct RxStreamsView: View {
    @Binding var selection: DaxChoice
    let api: ApiModel?
    let failedChannel: Int?

    private let streams = [
        Stream(id: 1, choice: .rx0),
        Stream(id: 2, choice: .rx1),
        Stream(id: 3, choice: .rx2),
        Stream(id: 4, choice: .rx3)
    ]

    var body: some View {
        VStack(spacing: 0) {
            Text("Dax RX Streams")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 6)
                .accessibilityAddTraits(.isHeader)

            ForEach(streams) { stream in
                let radioStream = radioStream(for: stream.id)
                let letter = sliceLetter(for: radioStream)
                let slice = attachedSlice(for: stream.id, letter: letter)
                StreamRow(
                    number: stream.id,
                    slice: letter,
                    radioStream: radioStream,
                    gain: Binding(
                        get: { Double(radioStream?.rxGain ?? 0) },
                        set: { value in
                            guard let radioStream, let slice else { return }
                            api?.daxRxGainSet(radioStream, sliceId: slice.id, gain: Int(value))
                        }
                    ),
                    canSetGain: radioStream != nil && slice != nil,
                    isSelected: selection == stream.choice,
                    requestFailed: failedChannel == stream.id
                ) {
                    selection = selection == stream.choice ? .none : stream.choice
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(idealWidth: 362, maxWidth: 380)
        .foregroundStyle(.white)
        .background(Color(white: 0.42), in: RoundedRectangle(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(.white.opacity(0.65))
                .allowsHitTesting(false)
        }
    }

    private func radioStream(for channel: Int) -> DaxRxAudio? {
        guard let api, let handle = api.connectionHandle else { return nil }
        return api.daxRxAudios.first { $0.daxChannel == channel && $0.clientHandle == handle }
    }

    private func sliceLetter(for stream: DaxRxAudio?) -> String? {
        guard let stream else { return nil }
        let letter = stream.sliceLetter.trimmingCharacters(in: .whitespacesAndNewlines)
        guard letter.count == 1, let character = letter.first,
              character.isASCII, character.isLetter else { return nil }
        return letter
    }

    private func attachedSlice(for channel: Int, letter: String?) -> Slice? {
        guard let api, let letter else { return nil }
        let matches = api.slices.filter { $0.daxChannel == channel && $0.sliceLetter == letter }
        if let ownSlice = matches.first(where: { $0.clientHandle == api.connectionHandle }) {
            return ownSlice
        }
        return matches.count == 1 ? matches.first : nil
    }

    private struct Stream: Identifiable {
        let id: Int
        let choice: DaxChoice
    }

    private struct StreamRow: View {
        let number: Int
        let slice: String?
        let radioStream: DaxRxAudio?
        @Binding var gain: Double
        let canSetGain: Bool
        let isSelected: Bool
        let requestFailed: Bool
        let select: () -> Void

        private var missingSlice: Bool {
            radioStream != nil && slice == nil
        }

        private var buttonColor: Color {
            if requestFailed { return .red }
            if missingSlice { return .yellow }
            return radioStream != nil && isSelected ? Color(red: 0.04, green: 0.35, blue: 0.66) : Color(white: 0.25)
        }

        private var status: LocalizedStringKey {
            if requestFailed { return "Error" }
            guard radioStream != nil else { return "Off" }
            return slice == nil ? "Created" : "Streaming"
        }

        var body: some View {
            Divider()
                .overlay(.white.opacity(0.4))

            HStack(alignment: .top, spacing: 10) {
                Button(action: select) {
                    Text(number, format: .number)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(requestFailed || missingSlice ? Color.black : .white)
                        .frame(width: 26, height: 28)
                        .background(
                            buttonColor,
                            in: RoundedRectangle(cornerRadius: 4)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Stream \(number)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])

                VStack(alignment: .leading, spacing: 7) {
                    slice.map { Text("Slice \($0)") } ?? Text("No Slice")
                    Text(status)
                        .font(.callout)
                }
                .frame(minWidth: 83, alignment: .leading)
                .padding(.top, 2)

                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        Text("RX Gain:")
                            .fixedSize()
                            .accessibilityHidden(true)

                        Slider(value: $gain, in: 0...100, step: 1) {
                            Text("Stream \(number) RX gain")
                        }
                        .labelsHidden()
                        .disabled(!canSetGain)
                        .controlSize(.small)
                        .tint(.blue)
                    }

                    if let radioStream {
                        TimelineView(.periodic(from: .now, by: 0.05)) { _ in
                            LevelMeter(level: radioStream.receiveLevel)
                        }
                    } else {
                        LevelMeter(level: nil)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .font(.subheadline)
            .padding(.vertical, 7)
            .padding(.trailing, 5)
        }
    }

    private struct LevelMeter: View {
        let level: Double?

        private let scaleColor = Color(red: 0.30, green: 0.72, blue: 0.92)

        var body: some View {
            VStack(spacing: 2) {
                HStack {
                    Text("−60 dB")
                    Spacer()
                    Text("0")
                }
                .font(.caption2.monospacedDigit())
                .foregroundStyle(scaleColor)

                Canvas { context, size in
                    let baseline: CGFloat = 4
                    var scale = Path()
                    scale.move(to: CGPoint(x: 0, y: baseline))
                    scale.addLine(to: CGPoint(x: size.width, y: baseline))

                    for tick in 0...30 {
                        let x = size.width * CGFloat(tick) / 30
                        scale.move(to: CGPoint(x: x, y: baseline))
                        scale.addLine(to: CGPoint(x: x, y: tick.isMultiple(of: 5) ? 0 : 2))
                    }

                    context.stroke(scale, with: .color(scaleColor.opacity(0.7)), lineWidth: 1)

                    if let level {
                        // Map the displayed −60 to 0 dB scale to the available width.
                        let fraction = min(max((level + 60) / 60, 0), 1)
                        let fill = CGRect(x: 0, y: 7, width: size.width * CGFloat(fraction), height: 3)
                        context.fill(Path(fill), with: .color(.red))
                    }
                }
                .frame(height: 11)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color(red: 0.025, green: 0.065, blue: 0.09), in: RoundedRectangle(cornerRadius: 3))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Receive level")
            .accessibilityValue(level.map { Text("\($0, format: .number) dB") } ?? Text("No signal"))
        }
    }
}

#Preview("RX Streams") {
    @Previewable @State var selection = DaxChoice.rx0
    RxStreamsView(selection: $selection, api: nil, failedChannel: nil)
        .frame(width: 362)
        .padding()
}
