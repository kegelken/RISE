import XCTest
@testable import StandUpTimer

@MainActor
final class TimerViewModelTests: XCTestCase {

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
}
