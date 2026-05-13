import SwiftUI

struct AlertView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 10) {
            Text("Time to stand up!")
                .font(.headline)
            Button("Start") {
                vm.startStanding()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Button("Skip") {
                vm.skip()
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(width: 280, height: 140)
        .background(Material.regular)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
