import SwiftUI
import UserNotifications

@main
struct StandUpTimerApp: App {
    @StateObject private var viewModel = TimerViewModel()

    init() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { _, error in
                #if DEBUG
                if let error { print("[App] Notification auth error: \(error)") }
                #endif
            }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 360, height: 260)
    }
}
