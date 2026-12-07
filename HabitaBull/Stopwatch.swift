//
// timing a hold or a cardio block. the numbers only, with no screen around
// them, so a test can ask what stopping at 37 seconds puts in the set.
//
// the README kept this open since the units went in: a plank is counted in
// seconds and a treadmill in minutes, and both were a stepper she typed into
// after the fact, which is asking somebody face down on a mat to remember how
// long they held it

import Foundation

struct Stopwatch: Equatable {
    /// How many seconds one of the lift's counts is: 1 on a hold, 60 on cardio.
    let perCount: Int
    /// The count she is aiming at, in the lift's own unit: 30 seconds, 20 minutes.
    let target: Int
    /// What a set of this lift can hold, in the lift's own unit. The stepper's
    /// limits, so the timer can never hand it a number it would not take.
    let range: ClosedRange<Int>

    /// A start time, not a number counting up. Same reason as the rest timer:
    /// the phone pauses timers when the screen locks, and a twenty minute run
    /// is done with the screen locked, but the start time is still right when
    /// she comes back.
    private(set) var startedAt: Date? = nil

    /// `startedAt` is for a stopwatch coming back after the app closed: it
    /// opens already running, from when she really pressed Start.
    init(perCount: Int, target: Int, range: ClosedRange<Int>, startedAt: Date? = nil) {
        self.perCount = max(1, perCount)
        self.target = target
        self.range = range
        self.startedAt = startedAt
    }

    var running: Bool { startedAt != nil }

    mutating func start(at now: Date = .now) {
        startedAt = now
    }

    /// Whole seconds since she pressed Start, as the clock shows them.
    func elapsed(at now: Date = .now) -> Int {
        guard let startedAt else { return 0 }
        return max(0, Int(now.timeIntervalSince(startedAt)))
    }

    /// The target, in seconds.
    var targetSeconds: Int { target * perCount }

    /// Whether she has got to the number she was aiming at. Past it is not
    /// over: it keeps counting, because whatever she holds after the target
    /// is hers too, and the app never stops a set for her.
    func reached(at now: Date = .now) -> Bool {
        running && targetSeconds > 0 && elapsed(at: now) >= targetSeconds
    }

    /// How far round the ring is, full at the target and staying full after.
    func progress(at now: Date = .now) -> Double {
        guard running, targetSeconds > 0 else { return 0 }
        return min(1, Double(elapsed(at: now)) / Double(targetSeconds))
    }

    /// What stopping now puts into the set, or nothing if it is too short to
    /// be one.
    ///
    /// Read off the clock she was looking at, not the raw interval: a hold
    /// shows 0:37 and is 37 seconds, never the 38 that 37.6 would round to,
    /// because the number logged has to be the number she saw. Cardio is the
    /// clock to the nearest minute, so 19:58 is the twenty minutes it was and
    /// 19:20 is nineteen.
    ///
    /// Under the shortest set the lift allows it is a false start, not a set:
    /// one second is a flinch. Nothing goes in and the stepper keeps what it
    /// had. Over the longest it is the longest, which is what the stepper
    /// would have done with it anyway.
    func count(at now: Date = .now) -> Int? {
        let seconds = elapsed(at: now)
        let counted = (seconds + perCount / 2) / perCount
        guard counted >= range.lowerBound else { return nil }
        return min(range.upperBound, counted)
    }

    /// "0:37", "12:05", "1:02:05".
    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        if s >= 3600 {
            return String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
        }
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// The clock read aloud. VoiceOver says "0:37" as "zero thirty seven",
    /// which is a time of day and not how long she held it.
    static func spoken(_ seconds: Int) -> String {
        let s = max(0, seconds)
        let hours = s / 3600, minutes = s / 60 % 60, rest = s % 60
        var parts: [String] = []
        if hours > 0 { parts.append("\(hours) \(hours == 1 ? "hour" : "hours")") }
        if minutes > 0 { parts.append("\(minutes) \(minutes == 1 ? "minute" : "minutes")") }
        if rest > 0 || parts.isEmpty { parts.append("\(rest) \(rest == 1 ? "second" : "seconds")") }
        return parts.joined(separator: " ")
    }
}
