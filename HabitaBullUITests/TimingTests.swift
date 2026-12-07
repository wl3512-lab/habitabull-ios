//
// timing a hold instead of typing it in. driven through the real log screen,
// because what matters is the number that lands in the stepper she logs from,
// and that is the one thing the stopwatch's own unit tests cannot see.
//
// a plank rather than a run: a run counts minutes and its shortest set is
// five of them, which is too long to wait for in a suite. the minute rounding
// is pinned in StopwatchTests instead

import XCTest

final class TimingTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest-skip-opening", "-uitest-reset", "-uitest-onboarded", "-uitest-hold-beats"]
        app.launch()
    }

    /// Seven seconds on the clock is seven seconds in the set, and Log set is
    /// still what logs it.
    func testATimedHoldPutsWhatTheClockSaidIntoTheSet() {
        let seconds = openAPlank()
        startTheClock()
        Thread.sleep(forTimeInterval: 7)
        app.buttons["Stop"].tap()

        XCTAssertTrue(app.buttons["Log set"].waitForExistence(timeout: 10),
                      "stopping the clock did not hand back to the log screen")
        let held = Int(seconds.value as? String ?? "") ?? 0
        // seven, plus however long the runner took to tap Stop
        XCTAssertTrue((7...12).contains(held), "seven seconds of plank came back as \(held)")
    }

    /// Start and straight back to Stop is a false start, not a one second set.
    func testAFalseStartLeavesTheNumberAlone() {
        let seconds = openAPlank()
        startTheClock()
        app.buttons["Stop"].tap()

        XCTAssertTrue(app.buttons["Log set"].waitForExistence(timeout: 10),
                      "stopping the clock did not hand back to the log screen")
        XCTAssertEqual(seconds.value as? String, "30", "a flinch replaced the thirty she was aiming for")
    }

    func testCancellingLeavesTheNumberAlone() {
        let seconds = openAPlank()
        startTheClock()
        Thread.sleep(forTimeInterval: 6)
        app.buttons["Cancel"].tap()

        XCTAssertTrue(app.buttons["Log set"].waitForExistence(timeout: 10),
                      "Cancel did not hand back to the log screen")
        XCTAssertEqual(seconds.value as? String, "30", "a cancelled timing still went into the set")
    }

    /// The app closing mid plank does not lose the plank. The start time is
    /// kept with the workout, so the stopwatch comes back running when the
    /// log screen does, and the seconds the app spent closed are counted:
    /// she did not stop holding because iOS stopped the app.
    func testAStopwatchComesBackRunningAfterTheAppCloses() {
        _ = openAPlank()
        startTheClock()
        Thread.sleep(forTimeInterval: 3)

        app.terminate()
        // everything it saved, kept: no reset this time
        app.launchArguments = ["-uitest-skip-opening", "-uitest-onboarded", "-uitest-hold-beats"]
        app.launch()

        let back = app.buttons["Continue workout"]
        XCTAssertTrue(back.waitForExistence(timeout: 30),
                      "the workout she was timing a plank in was not there")
        back.tap()
        let stop = app.buttons["Stop"]
        XCTAssertTrue(stop.waitForExistence(timeout: 10),
                      "the stopwatch did not come back running. on screen: "
                      + app.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " | "))
        XCTAssertNotEqual(app.staticTexts["stopwatch-clock"].label, "0 seconds",
                          "it came back, but from zero")
        Thread.sleep(forTimeInterval: 3)
        stop.tap()

        XCTAssertTrue(app.buttons["Log set"].waitForExistence(timeout: 10),
                      "stopping the clock did not hand back to the log screen")
        let held = Int(app.staticTexts["Seconds-number"].value as? String ?? "") ?? 0
        // three before it closed, however long the relaunch took, three after
        XCTAssertGreaterThanOrEqual(held, 6, "the time the app was closed was not counted: \(held)")
    }

    /// A squat is counted in reps, and a stopwatch on it is a control with
    /// nothing to measure.
    func testALiftCountedInRepsIsNotOfferedAClock() {
        let begin = app.buttons["Start workout"]
        XCTAssertTrue(begin.waitForExistence(timeout: 30), "Today never appeared")
        begin.tap()
        XCTAssertTrue(app.buttons["Log set"].waitForExistence(timeout: 10), "the log screen never opened")
        XCTAssertTrue(app.staticTexts["Reps-number"].exists, "the starter lift is not counted in reps")
        XCTAssertFalse(app.buttons["Time it"].exists, "a lift counted in reps was offered a stopwatch")
    }

    /// A quick workout with a plank in it, on the log screen, and the
    /// seconds stepper she logs from.
    ///
    /// December testing took "Quick workout instead" off a planned day, so
    /// this starts from the phone that has not agreed to a week, where the
    /// quick workout is the one action on Today (as WorkoutFlowTests does).
    private func openAPlank(line: UInt = #line) -> XCUIElement {
        app.terminate()
        app.launchArguments = ["-uitest-skip-opening", "-uitest-reset", "-uitest-onboarded",
                               "-uitest-noweek", "-uitest-hold-beats"]
        app.launch()
        let quick = app.buttons["Start a quick workout"]
        XCTAssertTrue(quick.waitForExistence(timeout: 30), "no way into a quick workout", line: line)
        quick.tap()

        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 10), "the picker has no search field", line: line)
        search.tap()
        search.typeText("Plank")
        let row = app.buttons["Plank"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 10), "Plank is not in the picker", line: line)
        row.tap()
        let addSets = app.buttons["Add 3 sets"]
        XCTAssertTrue(addSets.waitForExistence(timeout: 10), "the plank never asked for sets", line: line)
        addSets.tap()

        let seconds = app.staticTexts["Seconds-number"]
        XCTAssertTrue(seconds.waitForExistence(timeout: 10), "a plank is not counted in seconds", line: line)
        XCTAssertEqual(seconds.value as? String, "30", "a plank opens on thirty seconds", line: line)
        return seconds
    }

    private func startTheClock(line: UInt = #line) {
        let timeIt = app.buttons["Time it"]
        XCTAssertTrue(timeIt.waitForExistence(timeout: 10), "a plank was not offered a stopwatch", line: line)
        timeIt.tap()
        let start = app.buttons["Start"]
        XCTAssertTrue(start.waitForExistence(timeout: 10), "the stopwatch never opened", line: line)
        // nothing counts until she says so: getting into a plank is not the plank
        XCTAssertEqual(app.staticTexts["stopwatch-clock"].label, "0 seconds",
                       "the clock was running before she pressed Start", line: line)
        start.tap()
        XCTAssertTrue(app.buttons["Stop"].waitForExistence(timeout: 5),
                      "Start did not start it", line: line)
    }
}
