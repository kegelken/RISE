import SwiftUI
import Combine
import UserNotifications
import AppKit

enum TimerState: Equatable {
    case ready
    case idle
    case alert
    case standing
}

@MainActor
class TimerViewModel: ObservableObject {
    @Published var state: TimerState = .idle
    @Published var timeRemaining: Double = 0
    @Published var standingProgress: Double = 0.0
    @Published var isPaused = false
    @Published var showSettings = false

    private(set) var interval: Int {
        get { UserDefaults.standard.integer(forKey: "standupInterval").nonZero(or: 45) }
        set { UserDefaults.standard.set(newValue, forKey: "standupInterval") }
    }

    private(set) var duration: Int {
        get { UserDefaults.standard.integer(forKey: "standupDuration").nonZero(or: 5) }
        set { UserDefaults.standard.set(newValue, forKey: "standupDuration") }
    }

    var theme: AppTheme {
        get {
            AppTheme(rawValue: UserDefaults.standard.string(forKey: "appTheme") ?? "") ?? .r2d2
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "appTheme")
            objectWillChange.send()
        }
    }

    func setTheme(_ theme: AppTheme) {
        self.theme = theme
    }

    private var timerCancellable: AnyCancellable?

    init() {
        state = .ready
        timeRemaining = Double(interval * 60)
    }

    func start() {
        guard state == .ready else { return }
        transitionToIdle()
    }

    func startStanding() {
        guard state == .alert else { return }
        state = .standing
        timeRemaining = Double(duration * 60)
        standingProgress = 0.0
        startStandingTimer()
    }

    func skip() {
        guard state == .alert else { return }
        transitionToIdle()
    }

    func doneEarly() {
        guard state == .standing else { return }
        transitionToIdle()
    }

    func pause() {
        isPaused = true
        timerCancellable?.cancel()
    }

    func resume() {
        guard isPaused else { return }
        isPaused = false
        switch state {
        case .idle:     startIdleTimer()
        case .standing: startStandingTimer()
        case .ready, .alert: break
        }
    }

    func applySettings(interval: Int, duration: Int) {
        self.interval = interval
        self.duration = duration
        transitionToIdle()
    }

    private func startIdleTimer() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, !self.isPaused else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.fireAlert()
                }
            }
    }

    private func startStandingTimer() {
        let totalDuration = Double(duration * 60)
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                    self.standingProgress = min(1.0, 1.0 - (self.timeRemaining / totalDuration))
                } else {
                    self.transitionToIdle()
                }
            }
    }

    private func fireAlert() {
        timerCancellable?.cancel()
        state = .alert
        sendNotification()
        NSSound.beep()
    }

    private func transitionToIdle() {
        timerCancellable?.cancel()
        state = .idle
        timeRemaining = Double(interval * 60)
        standingProgress = 0.0
        startIdleTimer()
    }

    private func sendNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Time to stand up!"
        content.body = "You've been sitting for \(interval) minutes."
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request) { error in
            #if DEBUG
            if let error { print("[TimerViewModel] Notification error: \(error)") }
            #endif
        }
    }
}

private extension Int {
    func nonZero(or fallback: Int) -> Int { self == 0 ? fallback : self }
}
