import SwiftUI

struct ReadyView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 12) {
            Text("Stand Up Timer")
                .font(.headline)
            Text("Start the countdown to your first reminder.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Start") {
                vm.start()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .frame(width: 280, height: 140)
        .background(Material.regular)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
