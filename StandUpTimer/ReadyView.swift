import SwiftUI

struct ReadyView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        let c = vm.theme.colors
        VStack(spacing: 12) {
            Text("RISE")
                .font(.headline)
                .foregroundStyle(c.timerColor)
            Text("Start the countdown to your first reminder.")
                .font(.caption)
                .foregroundStyle(c.secondaryText)
                .multilineTextAlignment(.center)
            Button("Start") {
                vm.start()
            }
            .buttonStyle(.borderedProminent)
            .tint(c.timerColor)
            .controlSize(.large)
        }
        .padding()
        .frame(minWidth: 280, maxWidth: .infinity, minHeight: 140, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [c.backgroundStart, c.backgroundEnd],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
