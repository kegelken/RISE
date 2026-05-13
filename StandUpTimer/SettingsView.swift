import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: TimerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var interval: Int = 45
    @State private var duration: Int = 5

    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            Text("Theme")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.bottom, 2)

            VStack(spacing: 0) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    ThemeRow(theme: theme, isSelected: vm.theme == theme)
                        .contentShape(Rectangle())
                        .onTapGesture { vm.setTheme(theme) }
                    if theme != AppTheme.allCases.last {
                        Divider()
                    }
                }
            }
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.primary.opacity(0.1), lineWidth: 1)
            )

            Divider()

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
        .onAppear {
            interval = vm.interval
            duration = vm.duration
        }
        } // ScrollView
        .frame(minWidth: 300, minHeight: 200)
    }
}

private struct ThemeRow: View {
    let theme: AppTheme
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 10) {
            LinearGradient(
                colors: theme.swatchColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(width: 18, height: 18)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.primary.opacity(0.15), lineWidth: 0.5)
            )

            Text(theme.displayName)
                .font(.callout)
                .fontWeight(isSelected ? .semibold : .regular)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.primary.opacity(0.05) : Color.clear)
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
