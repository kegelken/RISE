import SwiftUI

struct IdleView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 8) {
            Text("Stand up in")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(formattedTime)
                .font(.system(size: 32, weight: .semibold, design: .monospaced))
            HStack(spacing: 16) {
                Button(vm.isPaused ? "Resume" : "Pause") {
                    vm.isPaused ? vm.resume() : vm.pause()
                }
                .buttonStyle(.plain)
                .font(.caption)
                Button {
                    vm.showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(width: 280, height: 140)
        .background(Material.regular)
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
