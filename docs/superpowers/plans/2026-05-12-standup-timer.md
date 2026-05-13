# Stand Up Timer — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a native macOS SwiftUI app with a floating NSPanel that reminds the user to stand up at a configurable interval and tracks a standing duration.

**Architecture:** A `TimerViewModel` `ObservableObject` drives all state transitions (idle → alert → standing → idle) and is shared as an `EnvironmentObject`. An `AppDelegate` creates an `NSPanel` configured as always-on-top, frameless, and draggable. `ContentView` routes to one of three state views based on `vm.state`.

**Tech Stack:** Swift 5.9+, SwiftUI, AppKit (NSPanel, NSSound), UserNotifications, XCTest, xcodegen

---

## File Map

| File | Purpose |
|------|---------|
| `project.yml` | xcodegen project spec |
| `StandUpTimer/StandUpTimerApp.swift` | `@main` entry point with `NSApplicationDelegateAdaptor` |
| `StandUpTimer/AppDelegate.swift` | Creates and configures `NSPanel` |
| `StandUpTimer/TimerViewModel.swift` | `ObservableObject`: state machine, timer, notifications, sound |
| `StandUpTimer/ContentView.swift` | Routes to state-specific view based on `vm.state` |
| `StandUpTimer/IdleView.swift` | Idle state UI — countdown + pause + settings button |
| `StandUpTimer/AlertView.swift` | Alert state UI — Start + Skip |
| `StandUpTimer/StandingView.swift` | Standing state UI — countdown in green + progress bar + Done early |
| `StandUpTimer/SettingsView.swift` | Settings modal with interval and duration steppers |
| `StandUpTimerTests/TimerViewModelTests.swift` | Unit tests for ViewModel state machine |

---

### Task 1: Initialize git repo and create Xcode project via xcodegen

**Files:**
- Create: `project.yml`
- Create: `StandUpTimer/Info.plist`
- Create: `StandUpTimer/StandUpTimer.entitlements`

- [ ] **Step 1: Initialize git repository**

```bash
git init
git commit --allow-empty -m "chore: initial commit"
```

Expected: empty repo with initial commit

- [ ] **Step 2: Install xcodegen if not present**

```bash
which xcodegen || brew install xcodegen
```

Expected: path to xcodegen binary printed

- [ ] **Step 3: Create project.yml**

Create `project.yml`:

```yaml
name: StandUpTimer
options:
  bundleIdPrefix: com.standuptimer
  deploymentTarget:
    macOS: "13.0"
  xcodeVersion: "15.0"
settings:
  base:
    SWIFT_VERSION: 5.9
    MACOSX_DEPLOYMENT_TARGET: 13.0
    ENABLE_HARDENED_RUNTIME: YES
    CODE_SIGN_STYLE: Automatic
    DEVELOPMENT_TEAM: ""
targets:
  StandUpTimer:
    type: application
    platform: macOS
    sources: StandUpTimer
    info:
      path: StandUpTimer/Info.plist
      properties:
        CFBundleName: StandUpTimer
        CFBundleIdentifier: com.standuptimer.app
        LSMinimumSystemVersion: "13.0"
        NSPrincipalClass: NSApplication
        NSHighResolutionCapable: true
        NSUserNotificationAlertStyle: alert
    entitlements:
      path: StandUpTimer/StandUpTimer.entitlements
      properties:
        com.apple.security.app-sandbox: false
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.standuptimer.app
  StandUpTimerTests:
    type: bundle.unit-test
    platform: macOS
    sources: StandUpTimerTests
    dependencies:
      - target: StandUpTimer
    settings:
      base:
        BUNDLE_LOADER: $(TEST_HOST)
        TEST_HOST: $(BUILT_PRODUCTS_DIR)/StandUpTimer.app/Contents/MacOS/StandUpTimer
```

- [ ] **Step 4: Create entitlements file**

Create `StandUpTimer/StandUpTimer.entitlements`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
    <key>com.apple.security.app-sandbox</key>
    <false/>
</dict></plist>
```

- [ ] **Step 5: Create Info.plist**

Create `StandUpTimer/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict/></plist>
```

- [ ] **Step 6: Generate Xcode project**

```bash
xcodegen generate
```

Expected: `StandUpTimer.xcodeproj` created with no errors

- [ ] **Step 7: Commit**

```bash
git add project.yml StandUpTimer/Info.plist StandUpTimer/StandUpTimer.entitlements StandUpTimer.xcodeproj
git commit -m "chore: scaffold Xcode project via xcodegen"
```

---

### Task 2: TimerViewModel — state machine (TDD)

**Files:**
- Create: `StandUpTimerTests/TimerViewModelTests.swift`
- Create: `StandUpTimer/TimerViewModel.swift`

- [ ] **Step 1: Create the test directory**

```bash
mkdir -p StandUpTimerTests
```

- [ ] **Step 2: Write failing tests**

Create `StandUpTimerTests/TimerViewModelTests.swift`:

```swift
import XCTest
@testable import StandUpTimer

@MainActor
final class TimerViewModelTests: XCTestCase {

    func test_initialState_isIdle() {
        let vm = TimerViewModel()
        XCTAssertEqual(vm.state, .idle)
    }

    func test_startStanding_transitionsAlertToStanding() {
        let vm = TimerViewModel()
        vm.state = .alert
        vm.startStanding()
        XCTAssertEqual(vm.state, .standing)
    }

    func test_skip_transitionsAlertToIdle() {
        let vm = TimerViewModel()
        vm.state = .alert
        vm.skip()
        XCTAssertEqual(vm.state, .idle)
    }

    func test_doneEarly_transitionsStandingToIdle() {
        let vm = TimerViewModel()
        vm.state = .standing
        vm.doneEarly()
        XCTAssertEqual(vm.state, .idle)
    }

    func test_timeRemainingOnInit_equalsIntervalInSeconds() {
        let vm = TimerViewModel()
        XCTAssertEqual(vm.timeRemaining, Double(vm.interval * 60))
    }
}
```

- [ ] **Step 3: Run tests to confirm they fail**

```bash
xcodebuild test -scheme StandUpTimer -destination 'platform=macOS' \
  -only-testing:StandUpTimerTests/TimerViewModelTests 2>&1 | tail -20
```

Expected: FAIL — `TimerViewModel` not found

- [ ] **Step 4: Create TimerViewModel**

Create `StandUpTimer/TimerViewModel.swift`:

```swift
import SwiftUI
import Combine
import UserNotifications
import AppKit

enum TimerState: Equatable {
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

    var interval: Int {
        get { UserDefaults.standard.integer(forKey: "standupInterval").nonZero(or: 45) }
        set { UserDefaults.standard.set(newValue, forKey: "standupInterval") }
    }

    var duration: Int {
        get { UserDefaults.standard.integer(forKey: "standupDuration").nonZero(or: 5) }
        set { UserDefaults.standard.set(newValue, forKey: "standupDuration") }
    }

    private var timerCancellable: AnyCancellable?

    init() {
        timeRemaining = Double(interval * 60)
        startIdleTimer()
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
        startIdleTimer()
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
                    self.standingProgress = 1.0 - (self.timeRemaining / totalDuration)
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
        UNUserNotificationCenter.current().add(request)
    }
}

private extension Int {
    func nonZero(or fallback: Int) -> Int { self == 0 ? fallback : self }
}
```

- [ ] **Step 5: Run tests to confirm they pass**

```bash
xcodebuild test -scheme StandUpTimer -destination 'platform=macOS' \
  -only-testing:StandUpTimerTests/TimerViewModelTests 2>&1 | tail -20
```

Expected: PASS — 5 tests pass

- [ ] **Step 6: Commit**

```bash
git add StandUpTimer/TimerViewModel.swift StandUpTimerTests/TimerViewModelTests.swift
git commit -m "feat: TimerViewModel state machine with tests"
```

---

### Task 3: App entry point and NSPanel

**Files:**
- Create: `StandUpTimer/StandUpTimerApp.swift`
- Create: `StandUpTimer/AppDelegate.swift`
- Create: `StandUpTimer/ContentView.swift` (placeholder)

- [ ] **Step 1: Create App entry point**

Create `StandUpTimer/StandUpTimerApp.swift`:

```swift
import SwiftUI

@main
struct StandUpTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}
```

- [ ] **Step 2: Create AppDelegate with NSPanel**

Create `StandUpTimer/AppDelegate.swift`:

```swift
import AppKit
import SwiftUI
import UserNotifications

class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel?
    let viewModel = TimerViewModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { _, _ in }
        setupPanel()
    }

    private func setupPanel() {
        let size = NSSize(width: 280, height: 140)
        let hosting = NSHostingView(
            rootView: ContentView().environmentObject(viewModel)
        )
        hosting.frame = NSRect(origin: .zero, size: size)

        let panel = NSPanel(
            contentRect: hosting.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isMovableByWindowBackground = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.contentView = hosting

        if let screen = NSScreen.main {
            let margin: CGFloat = 20
            let x = screen.visibleFrame.maxX - size.width - margin
            let y = screen.visibleFrame.minY + margin
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }

        panel.orderFrontRegardless()
        self.panel = panel
    }
}
```

- [ ] **Step 3: Create placeholder ContentView**

Create `StandUpTimer/ContentView.swift`:

```swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        Text("Loading…")
            .frame(width: 280, height: 140)
    }
}
```

- [ ] **Step 4: Build to confirm compilation**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED`

- [ ] **Step 5: Commit**

```bash
git add StandUpTimer/StandUpTimerApp.swift StandUpTimer/AppDelegate.swift StandUpTimer/ContentView.swift
git commit -m "feat: NSPanel floating window with AppDelegate"
```

---

### Task 4: IdleView + ContentView routing

**Files:**
- Create: `StandUpTimer/IdleView.swift`
- Create: `StandUpTimer/AlertView.swift` (stub)
- Create: `StandUpTimer/StandingView.swift` (stub)
- Modify: `StandUpTimer/ContentView.swift`

- [ ] **Step 1: Create IdleView**

Create `StandUpTimer/IdleView.swift`:

```swift
import SwiftUI

struct IdleView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 8) {
            Text("Stand up in")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(formattedTime)
                .font(.system(size: 32, weight: .semibold, design: .monospaced))
            HStack(spacing: 16) {
                Button(vm.isPaused ? "Resume" : "Pause") {
                    vm.isPaused ? vm.resume() : vm.pause()
                }
                .buttonStyle(.plain)
                .font(.caption)
                Button("Settings") {
                    vm.showSettings = true
                }
                .buttonStyle(.plain)
                .font(.caption)
            }
        }
        .frame(width: 280, height: 140)
        .background(Material.regular)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .sheet(isPresented: $vm.showSettings) {
            SettingsView().environmentObject(vm)
        }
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
```

- [ ] **Step 2: Create stub AlertView**

Create `StandUpTimer/AlertView.swift`:

```swift
import SwiftUI

struct AlertView: View {
    var body: some View { Text("Alert") }
}
```

- [ ] **Step 3: Create stub StandingView**

Create `StandUpTimer/StandingView.swift`:

```swift
import SwiftUI

struct StandingView: View {
    var body: some View { Text("Standing") }
}
```

- [ ] **Step 4: Create stub SettingsView to satisfy IdleView**

Create `StandUpTimer/SettingsView.swift`:

```swift
import SwiftUI

struct SettingsView: View {
    var body: some View { Text("Settings") }
}
```

- [ ] **Step 5: Update ContentView to route by state**

Replace entire `StandUpTimer/ContentView.swift` with:

```swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        Group {
            switch vm.state {
            case .idle:    IdleView()
            case .alert:   AlertView()
            case .standing: StandingView()
            }
        }
    }
}
```

- [ ] **Step 6: Build**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED`

- [ ] **Step 7: Commit**

```bash
git add StandUpTimer/IdleView.swift StandUpTimer/ContentView.swift \
        StandUpTimer/AlertView.swift StandUpTimer/StandingView.swift \
        StandUpTimer/SettingsView.swift
git commit -m "feat: IdleView with countdown display and state routing"
```

---

### Task 5: AlertView

**Files:**
- Modify: `StandUpTimer/AlertView.swift`

- [ ] **Step 1: Implement AlertView**

Replace entire `StandUpTimer/AlertView.swift` with:

```swift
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
            .foregroundColor(.secondary)
        }
        .frame(width: 280, height: 140)
        .background(Material.regular)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
```

- [ ] **Step 2: Build**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

```bash
git add StandUpTimer/AlertView.swift
git commit -m "feat: AlertView with Start and Skip actions"
```

---

### Task 6: StandingView with progress bar

**Files:**
- Modify: `StandUpTimer/StandingView.swift`

- [ ] **Step 1: Implement StandingView**

Replace entire `StandUpTimer/StandingView.swift` with:

```swift
import SwiftUI

struct StandingView: View {
    @EnvironmentObject var vm: TimerViewModel

    var body: some View {
        VStack(spacing: 8) {
            Text("Keep standing!")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(formattedTime)
                .font(.system(size: 32, weight: .semibold, design: .monospaced))
                .foregroundColor(.green)
            ProgressView(value: vm.standingProgress)
                .tint(.green)
                .frame(width: 200)
            Button("Done early") {
                vm.doneEarly()
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .frame(width: 280, height: 140)
        .background(Material.regular)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var formattedTime: String {
        let total = Int(vm.timeRemaining)
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }
}
```

- [ ] **Step 2: Build**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

```bash
git add StandUpTimer/StandingView.swift
git commit -m "feat: StandingView with green countdown and progress bar"
```

---

### Task 7: SettingsView

**Files:**
- Modify: `StandUpTimer/SettingsView.swift`

- [ ] **Step 1: Implement SettingsView**

Replace entire `StandUpTimer/SettingsView.swift` with:

```swift
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: TimerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var interval: Int = 45
    @State private var duration: Int = 5

    var body: some View {
        Form {
            Stepper("Sit interval: \(interval) min", value: $interval, in: 1...120)
            Stepper("Stand duration: \(duration) min", value: $duration, in: 1...30)
        }
        .padding()
        .frame(width: 300, height: 120)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    vm.applySettings(interval: interval, duration: duration)
                    dismiss()
                }
            }
        }
        .onAppear {
            interval = vm.interval
            duration = vm.duration
        }
    }
}
```

- [ ] **Step 2: Build**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

```bash
git add StandUpTimer/SettingsView.swift
git commit -m "feat: SettingsView with interval and duration steppers"
```

---

### Task 8: Final verification

- [ ] **Step 1: Run all unit tests**

```bash
xcodebuild test -scheme StandUpTimer -destination 'platform=macOS' 2>&1 | tail -20
```

Expected: 5 tests pass, 0 failures

- [ ] **Step 2: Full build**

```bash
xcodebuild build -scheme StandUpTimer -destination 'platform=macOS' 2>&1 \
  | grep -E "error:|warning:|BUILD SUCCEEDED|BUILD FAILED"
```

Expected: `BUILD SUCCEEDED` with no errors

- [ ] **Step 3: Commit**

```bash
git commit -m "feat: complete StandUpTimer — all tests passing, all views implemented"
```
