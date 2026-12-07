//
// what stopping the clock puts into a set. the screen around it cannot be
// asked, so the rules it reads live in Stopwatch and are asked here

import XCTest
@testable import HabitaBull

final class StopwatchTests: XCTestCase {
    private let zero = Date(timeIntervalSince1970: 1_800_000_000)

    // not `run()`: XCTestCase already has one, and calling it here runs the test
    private func aPlank(target: Int = 30) -> Stopwatch {
        Stopwatch(perCount: 1, target: target, range: 5...600)
    }

    private func aRun(target: Int = 20) -> Stopwatch {
        Stopwatch(perCount: 60, target: target, range: 5...240)
    }

    private func after(_ seconds: TimeInterval) -> Date {
        zero.addingTimeInterval(seconds)
    }

    func testNothingHasHappenedBeforeStart() {
        let watch = aPlank()
        XCTAssertFalse(watch.running)
        XCTAssertEqual(watch.elapsed(at: after(100)), 0)
        XCTAssertFalse(watch.reached(at: after(100)))
        XCTAssertEqual(watch.progress(at: after(100)), 0)
        XCTAssertNil(watch.count(at: after(100)), "a clock nobody started has nothing to log")
    }

    /// The number logged is the number on the clock: 37.6 seconds shows 0:37
    /// and is 37, not the 38 that rounding the interval would give.
    func testAHoldLogsWhatTheClockShowed() {
        var watch = aPlank()
        watch.start(at: zero)
        XCTAssertEqual(watch.elapsed(at: after(37.6)), 37)
        XCTAssertEqual(Stopwatch.clock(watch.elapsed(at: after(37.6))), "0:37")
        XCTAssertEqual(watch.count(at: after(37.6)), 37)
    }

    func testCardioLogsTheClockToTheNearestMinute() {
        var watch = aRun()
        watch.start(at: zero)
        XCTAssertEqual(watch.count(at: after(19 * 60 + 58)), 20, "19:58 was the twenty minutes")
        XCTAssertEqual(watch.count(at: after(19 * 60 + 20)), 19, "19:20 is nineteen")
        XCTAssertEqual(watch.count(at: after(19 * 60 + 30)), 20, "half a minute goes up")
    }

    /// One second is a flinch. Stopping under the shortest set the lift
    /// allows is a false start, and the stepper keeps what it had.
    func testTooShortToBeASetIsNotOne() {
        var watch = aPlank()
        watch.start(at: zero)
        XCTAssertNil(watch.count(at: after(4.9)))
        XCTAssertEqual(watch.count(at: after(5)), 5)

        var cardio = aRun()
        cardio.start(at: zero)
        XCTAssertNil(cardio.count(at: after(4 * 60 + 29)), "four and a half minutes is not five")
        XCTAssertEqual(cardio.count(at: after(4 * 60 + 30)), 5)
    }

    /// Past the longest the stepper takes is the longest, which is what the
    /// stepper would have done with a typed number anyway.
    func testPastTheLongestIsTheLongest() {
        var watch = aPlank()
        watch.start(at: zero)
        XCTAssertEqual(watch.count(at: after(900)), 600)
    }

    /// Reaching the target does not end anything. It keeps counting, the
    /// ring stays full, and what she holds after it is logged too.
    func testTheTargetIsAMarkNotAStop() {
        var watch = aPlank(target: 30)
        watch.start(at: zero)
        XCTAssertFalse(watch.reached(at: after(29.9)))
        XCTAssertEqual(watch.progress(at: after(15)), 0.5, accuracy: 0.0001)
        XCTAssertTrue(watch.reached(at: after(30)))
        XCTAssertTrue(watch.reached(at: after(45)))
        XCTAssertEqual(watch.progress(at: after(45)), 1)
        XCTAssertEqual(watch.count(at: after(45)), 45)
    }

    func testCardioReachesItsTargetInMinutes() {
        var watch = aRun(target: 20)
        watch.start(at: zero)
        XCTAssertEqual(watch.targetSeconds, 1200)
        XCTAssertFalse(watch.reached(at: after(19 * 60 + 59)))
        XCTAssertTrue(watch.reached(at: after(20 * 60)))
    }

    /// A clock that somehow reads a start in the future reads zero, not a
    /// negative hold.
    func testAStartInTheFutureIsZero() {
        var watch = aPlank()
        watch.start(at: after(10))
        XCTAssertEqual(watch.elapsed(at: zero), 0)
        XCTAssertNil(watch.count(at: zero))
    }

    func testTheClockReadsLikeAClock() {
        XCTAssertEqual(Stopwatch.clock(0), "0:00")
        XCTAssertEqual(Stopwatch.clock(7), "0:07")
        XCTAssertEqual(Stopwatch.clock(725), "12:05")
        XCTAssertEqual(Stopwatch.clock(3725), "1:02:05")
        XCTAssertEqual(Stopwatch.clock(-3), "0:00")
    }

    func testTheClockReadsAloudAsHowLongNotAsATime() {
        XCTAssertEqual(Stopwatch.spoken(0), "0 seconds")
        XCTAssertEqual(Stopwatch.spoken(1), "1 second")
        XCTAssertEqual(Stopwatch.spoken(37), "37 seconds")
        XCTAssertEqual(Stopwatch.spoken(60), "1 minute")
        XCTAssertEqual(Stopwatch.spoken(725), "12 minutes 5 seconds")
        XCTAssertEqual(Stopwatch.spoken(3725), "1 hour 2 minutes 5 seconds")
    }
}
