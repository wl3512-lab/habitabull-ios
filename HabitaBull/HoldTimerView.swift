//
// a stopwatch for the lifts counted in time: a plank in seconds, a treadmill
// in minutes. the same rule as the rest timer: it tells her when she reaches
// the number she was aiming at, buzzes once, and never stops by itself.
// whatever she holds past the target is hers too
//
// it fills in the number and nothing else. Stop hands the time back to the
// log screen's stepper and Log set is still the one way a set gets logged, so
// a clock left running while she got up off the mat can be put right before
// it counts, and every set goes through the same door

import Combine
import SwiftUI
import UIKit
import UserNotifications

struct HoldTimerView: View {
    let liftName: String
    /// "sec" or "min", the lift's own unit, for the line under the clock
    let unit: String
    /// A hold keeps the screen awake, because a phone on the floor in front
    /// of a plank locks itself at thirty seconds, which is exactly when she
    /// wants to see it. Cardio does not: a phone in a pocket with its screen
    /// held on is a phone pressing Stop by itself.
    let isHold: Bool
    /// When she pressed Start, for the workout to keep. A stopwatch that
    /// opens already running, after the app closed, has already been saved.
    let onStart: (Date) -> Void
    /// What goes into the set, in the lift's unit. Nothing when she called it
    /// off, or stopped it too soon for it to be a set.
    let onDone: (Int?) -> Void

    @State private var watch: Stopwatch
    @State private var now = Date.now

    init(liftName: String, unit: String, isHold: Bool, watch: Stopwatch,
         onStart: @escaping (Date) -> Void = { _ in },
         onDone: @escaping (Int?) -> Void) {
        self.liftName = liftName
        self.unit = unit
        self.isHold = isHold
        self.onStart = onStart
        self.onDone = onDone
        _watch = State(initialValue: watch)
    }

    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var elapsed: Int { watch.elapsed(at: now) }
    private var reached: Bool { watch.reached(at: now) }

    var body: some View {
        // a scroll view at least a screen tall, like the rest screen, so the
        // largest text sizes push the buttons down rather than over the clock
        GeometryReader { screen in
            ScrollView {
                column(in: screen.size)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(.ground)
        .onReceive(tick) { date in now = date }
        // one buzz, only on the change to reached
        .sensoryFeedback(.success, trigger: reached) { _, isReached in isReached }
        .onChange(of: reached) { _, isReached in
            if isReached { Chime.play() }
        }
        .onAppear {
            if isHold { UIApplication.shared.isIdleTimerDisabled = true }
            // back after the app closed, still short of the target: the alert
            // belonged to the process that queued it, so it is queued again.
            // Same id, so this replaces rather than doubles
            if let startedAt = watch.startedAt, !isHold, watch.targetSeconds > 0,
               !watch.reached(at: .now) {
                remindAtTarget(from: startedAt)
            }
        }
        // every way off this screen, including ones that are not a button
        .onDisappear {
            if isHold { UIApplication.shared.isIdleTimerDisabled = false }
            HoldAlert.cancel()
        }
    }

    private func column(in screen: CGSize) -> some View {
        VStack(spacing: 24) {
            Text(liftName)
                .font(.head)
                .foregroundStyle(.dim)

            ZStack {
                Circle()
                    .stroke(.raise, lineWidth: 16)
                Circle()
                    .trim(from: 0, to: watch.progress(at: now))
                    .stroke(reached ? .done : .brandCyan, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(Stopwatch.clock(elapsed))
                    .font(.hero)
                    .monospacedDigit()
                    .foregroundStyle(.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 28)
                    .accessibilityLabel(Stopwatch.spoken(elapsed))
                    .accessibilityIdentifier("stopwatch-clock")
            }
            .frame(width: 220, height: 220)
            .padding(.top, 8)

            Text(status)
                .font(.bodyText)
                .foregroundStyle(reached ? .done : .dim)
                .multilineTextAlignment(.center)
                .monospacedDigit()
                .frame(maxWidth: .infinity)

            Spacer()

            // big button at the bottom, where the thumb already is. Start is
            // a press of her own rather than the screen opening: getting down
            // into a plank takes a few seconds, and they are not the plank
            if watch.running {
                Pill(title: "Stop") {
                    HoldAlert.cancel()
                    onDone(watch.count(at: .now))
                }
                .accessibilityHint("Puts the time into the set. Log set still logs it")
            } else {
                Pill(title: "Start", action: begin)
            }

            Button {
                HoldAlert.cancel()
                onDone(nil)
            } label: {
                // the frame inside the label, so the 44 points are the button
                Text("Cancel")
                    .font(.head)
                    .foregroundStyle(.dim)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Closes the stopwatch and leaves the number as it was")
        }
        .padding(24)
        .frame(minWidth: screen.width, minHeight: screen.height)
    }

    /// The line under the clock: what she is aiming for, then that she got
    /// there. The target is a number she can see coming, not a finish line.
    private var status: String {
        let aim = watch.target > 0 ? "\(watch.target) \(unit)" : nil
        if reached, let aim { return "That's \(aim). Stop whenever you're done." }
        guard let aim else { return watch.running ? "" : "Start when you're set." }
        return watch.running ? "Aiming for \(aim)" : "Aiming for \(aim). Start when you're set."
    }

    private func begin() {
        // on a whole second, rounded up. The workout file keeps times to the
        // second, so a start at 12:00:00.7 would come back after the app
        // closed as 12:00:00 and the clock would read more than she held.
        // Rounding up costs her a fraction of a second at the start instead,
        // and the clock on screen and the one saved are the same clock
        let at = Date(timeIntervalSince1970: Date.now.timeIntervalSince1970.rounded(.up))
        watch.start(at: at)
        now = .now
        onStart(at)
        // only for cardio. a hold is done with the app open in front of her,
        // where iOS shows no banner anyway and the chime does the job. A run
        // is done with the phone locked in a pocket, and that is where the
        // alert is the only thing that can tell her
        if !isHold, watch.targetSeconds > 0 {
            remindAtTarget(from: at)
        }
    }

    private func remindAtTarget(from startedAt: Date) {
        HoldAlert.schedule(at: startedAt.addingTimeInterval(TimeInterval(watch.targetSeconds)),
                           title: liftName, body: "That's \(watch.target) \(unit).")
    }
}

/// The alert at the end of a timed block, with the phone locked.
///
/// Its own id, so it can never touch the rest alert, and the same ordering as
/// `RestAlert`: one ask at a time, newest last, and an ask that is no longer
/// current takes its alert back once its add has landed, because a removal
/// cannot take back a request that is not there yet.
@MainActor
enum HoldAlert {
    static let id = "hold"
    private static var pending: Task<Void, Never>?
    private static var now = 0

    static func schedule(at when: Date, title: String, body: String) {
        now += 1
        let mine = now
        drop()
        let queued = pending
        pending = Task {
            await queued?.value
            guard mine == now else { return }
            let allowed = (try? await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])) ?? false
            let left = when.timeIntervalSinceNow
            guard allowed, mine == now, left > 0.5 else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = UNNotificationSound(named: UNNotificationSoundName("chime.wav"))
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: left, repeats: false)
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
            _ = try? await UNUserNotificationCenter.current().add(request)
            if mine != now { drop() }
        }
    }

    static func cancel() {
        now += 1
        drop()
    }

    private static func drop() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}

#Preview {
    HoldTimerView(liftName: "Plank", unit: "sec", isHold: true,
                  watch: Stopwatch(perCount: 1, target: 30, range: 5...600)) { _ in }
}
