//
// a stopwatch she started, kept with the workout so it survives the app
// closing. the screen that brings it back cannot be asked from here; what can
// is whether the store keeps it, gives it back, and lets go of it whenever
// the set it points at stops being that set

import XCTest
@testable import HabitaBull

final class RunningClockTests: XCTestCase {
    private var file: URL!
    private var store: SessionStore!
    /// A whole second, because the file keeps times to the second
    private let pressed = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        file = URL.temporaryDirectory.appending(path: "sessions-\(UUID().uuidString).json")
        store = SessionStore(fileURL: file)
        store.startQuickWorkout()
        store.addLift("plank", sets: 3)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: file)
    }

    /// The app closing and opening again, as far as the workout is concerned.
    private func reopened() -> SessionStore { SessionStore(fileURL: file) }

    func testAStopwatchSurvivesTheAppClosing() {
        store.startClock(at: pressed, lift: 0, set: 0, target: 45)
        XCTAssertEqual(reopened().openSession?.clock,
                       RunningClock(startedAt: pressed, lift: 0, set: 0, target: 45),
                       "the stopwatch she started was gone when the app came back")
    }

    /// What it reads when it comes back is the time since she pressed Start,
    /// the minutes the app spent closed included.
    func testAStopwatchThatComesBackHasKeptRunning() throws {
        store.startClock(at: pressed, lift: 0, set: 0, target: 30)
        let clock = try XCTUnwrap(reopened().openSession?.clock)
        let watch = Stopwatch(perCount: 1, target: clock.target, range: 5...600,
                              startedAt: clock.startedAt)
        XCTAssertTrue(watch.running, "it came back stopped")
        XCTAssertEqual(watch.count(at: pressed.addingTimeInterval(42)), 42)
    }

    func testStoppingItLetsItGo() {
        store.startClock(at: pressed, lift: 0, set: 0, target: 30)
        store.clearClock()
        XCTAssertNil(reopened().openSession?.clock, "a stopwatch she stopped came back running")
    }

    func testFinishingTheWorkoutLetsItGo() {
        store.startClock(at: pressed, lift: 0, set: 0, target: 30)
        _ = store.logSet(onExercise: 0, weight: 0, reps: 30)
        store.finishWorkout()
        XCTAssertNil(reopened().sessions.last?.clock, "a finished workout kept a stopwatch running")
    }

    /// Taking a lift out moves every lift after it up one, so the lift a
    /// saved stopwatch points at is not the lift it was started on any more.
    func testTakingALiftOutLetsItGo() {
        store.addLift("treadmill", sets: 1)
        store.startClock(at: pressed, lift: 1, set: 0, target: 20)
        store.removeLift(at: 0)
        XCTAssertNil(reopened().openSession?.clock,
                     "a treadmill's stopwatch was left pointing at whatever moved into its place")
    }

    func testSwappingTheLiftLetsItGo() {
        store.startClock(at: pressed, lift: 0, set: 0, target: 30)
        store.swapLift(at: 0, to: "treadmill")
        XCTAssertNil(reopened().openSession?.clock)
    }

    /// Dropping the set it was timing takes the stopwatch with it. Dropping a
    /// set after it does not.
    func testDroppingTheSetItWasTimingLetsItGo() {
        store.startClock(at: pressed, lift: 0, set: 1, target: 30)
        store.dropSet(fromExercise: 0)
        XCTAssertNotNil(store.openSession?.clock, "dropping the third set stopped the second set's clock")
        store.dropSet(fromExercise: 0)
        XCTAssertNil(store.openSession?.clock, "the set it was timing is gone and the clock was not")
    }

    func testAStopwatchOnASetThatIsNotThereIsNotKept() {
        store.startClock(at: pressed, lift: 0, set: 7, target: 30)
        XCTAssertNil(store.openSession?.clock)
        store.startClock(at: pressed, lift: 4, set: 0, target: 30)
        XCTAssertNil(store.openSession?.clock)
    }
}
