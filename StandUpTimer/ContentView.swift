import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        Group {
            switch vm.state {
            case .ready:    ReadyView()
            case .idle:     IdleView()
            case .alert:    AlertView()
            case .standing: StandingView()
            }
        }
        .sheet(isPresented: $vm.showSettings) {
            SettingsView().environmentObject(vm)
        }
    }
}
