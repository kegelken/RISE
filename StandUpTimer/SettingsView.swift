import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: TimerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var interval: Int = 45
    @State private var duration: Int = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SettingsRow(label: "Sit interval", value: $interval, range: 1...120)
            SettingsRow(label: "Stand duration", value: $duration, range: 1...30)
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.cancelAction)
                Button("Done") {
                    if interval != vm.interval || duration != vm.duration {
                        vm.applySettings(interval: interval, duration: duration)
                    }
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 300, height: 120)
        .onAppear {
            interval = vm.interval
            duration = vm.duration
        }
    }
}

private struct SettingsRow: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    @State private var text: String = ""

    var body: some View {
        HStack {
            Text(label)
                .font(.callout)
            Spacer()
            TextField("", text: $text)
                .frame(width: 44)
                .multilineTextAlignment(.center)
                .textFieldStyle(.roundedBorder)
                .onAppear { text = "\(value)" }
                .onChange(of: text) { newValue in
                    let digits = newValue.filter(\.isNumber)
                    if digits != newValue { text = digits }
                    if let n = Int(digits) {
                        value = min(max(n, range.lowerBound), range.upperBound)
                    }
                }
            Text("min")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}
