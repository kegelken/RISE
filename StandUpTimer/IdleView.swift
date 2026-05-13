import SwiftUI

struct IdleView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        let c = vm.theme.colors
        VStack(spacing: 8) {
            Text("Stand up in")
                .font(.caption)
                .foregroundStyle(c.secondaryText)
            Text(formattedTime)
                .font(.system(size: 32, weight: .semibold, design: .monospaced))
                .foregroundStyle(c.timerColor)
            ThemedProgressBar(value: progressValue, colors: c)
                .frame(width: 200)
            HStack(spacing: 16) {
                Button(vm.isPaused ? "Resume" : "Pause") {
                    vm.isPaused ? vm.resume() : vm.pause()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(c.timerColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(c.buttonTint)
                .clipShape(Capsule())
                Button {
                    vm.showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.caption)
                        .foregroundStyle(c.timerColor)
                }
                .buttonStyle(.plain)
                .padding(6)
                .background(c.buttonTint)
                .clipShape(Circle())
            }
        }
        .frame(minWidth: 280, maxWidth: .infinity, minHeight: 140, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [c.backgroundStart, c.backgroundEnd],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var progressValue: Double {
        let total = Double(vm.interval * 60)
        guard total > 0 else { return 0 }
        return 1.0 - (vm.timeRemaining / total)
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
