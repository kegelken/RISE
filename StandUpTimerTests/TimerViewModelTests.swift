import XCTest
@testable import StandUpTimer

@MainActor
final class TimerViewModelTests: XCTestCase {

    override func setUp() {
        super.setUp()
        UserDefaults.standard.removeObject(forKey: "appTheme")
    }

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: "appTheme")
        super.tearDown()
    }

    func test_initialState_isReady() {
        let vm = TimerViewModel()
        XCTAssertEqual(vm.state, .ready)
    }

    func test_start_transitionsReadyToIdle() {
        let vm = TimerViewModel()
        vm.start()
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

    func test_resume_whileStanding_staysInStandingState() {
        let vm = TimerViewModel()
        vm.state = .standing
        vm.timeRemaining = 120
        vm.pause()
        XCTAssertTrue(vm.isPaused)
        vm.resume()
        XCTAssertFalse(vm.isPaused)
        XCTAssertEqual(vm.state, .standing)
        XCTAssertEqual(vm.timeRemaining, 120)
    }

    func test_defaultTheme_isR2D2() {
        let vm = TimerViewModel()
        XCTAssertEqual(vm.theme, .r2d2)
    }

    func test_setTheme_persistsToUserDefaults() {
        let vm = TimerViewModel()
        vm.setTheme(.pikachu)
        XCTAssertEqual(vm.theme, .pikachu)
        XCTAssertEqual(UserDefaults.standard.string(forKey: "appTheme"), "pikachu")
    }

    func test_allThemes_haveDisplayName() {
        for theme in AppTheme.allCases {
            XCTAssertFalse(theme.displayName.isEmpty)
        }
    }
}
