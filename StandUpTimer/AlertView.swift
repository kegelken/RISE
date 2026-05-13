import SwiftUI

struct AlertView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        let c = vm.theme.colors
        VStack(spacing: 10) {
            Text("Time to stand up!")
                .font(.headline)
                .foregroundStyle(c.timerColor)
            Button("Start") {
                vm.startStanding()
            }
            .buttonStyle(.borderedProminent)
            .tint(c.timerColor)
            .controlSize(.large)
            Button("Skip") {
                vm.skip()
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
}
