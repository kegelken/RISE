import SwiftUI

struct StandingView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        let c = vm.theme.colors
        VStack(spacing: 8) {
            Text("Keep standing!")
                .font(.caption)
                .foregroundStyle(c.secondaryText)
            Text(formattedTime)
                .font(.system(size: 32, weight: .semibold, design: .monospaced))
                .foregroundStyle(c.timerColor)
            ThemedProgressBar(value: vm.standingProgress, colors: c)
                .frame(width: 200)
            Button("Done early") {
                vm.doneEarly()
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(c.secondaryText)
        }
        .frame(minWidth: 280, maxWidth: .infinity, minHeight: 140, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [c.backgroundStart, c.backgroundEnd],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var formattedTime: String {
        let total = Int(vm.timeRemaining)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }
}
