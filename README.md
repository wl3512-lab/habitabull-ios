# HabitaBull – iOS

native SwiftUI version of [HabitaBull Lifting](https://github.com/wl3512-lab/habitabull-lifting) (the web app, [habitabull.vercel.app](https://habitabull.vercel.app)). final project for Mobile App Development Lab (molab), fall 2026

why native: the web app can't do the stuff a gym app needs most. it can't send a notification, can't buzz on iPhone, can't show anything on the lock screen. the web version is the design spec, the code is all new Swift

## so far

a full workout loop, saved on the phone with no account and no signal:

- **today:** what's on for today, then Start or Continue. tells you when you're done
- **log a set:** one set at a time, big steppers for one thumb, tap a number to type it. what you just logged opens the next set of that lift
- **set bar:** shows where you are. tap a green set to redo it
- **rest:** starts after every set, with a notification and a buzz. change how many sets are left from here
- **lock screen and Dynamic Island:** the rest countdown keeps running with the phone locked (Live Activity)
- **confirmations:** logged, new lift and new best, each with its own vibration, then a finished screen
- **the 1/2 menu:** jump between lifts or add one, from 67 lifts or your own
- **end:** the one way out. asks before finishing, and Continue picks up anything unfinished
- **picks up where you left off:** your lift and any running rest survive the app closing, and a workout left open offers to resume for 24 hours
- **quick workout, swap a lift, load the bar:** start with no plan, swap a lift you haven't started, or load by plate
- **time a hold or a run:** a stopwatch on planks and cardio that fills in the seconds or minutes for you

## on purpose different from the web app

the web app is v1 and this one is allowed to be better: set count controls only on rest, add a lift only in the menu, one End button instead of End plus Finish

## the first run

three screens, then you lift. a name, why you lift, and how long you rest, each one skippable

- **why you lift** is kept in her words and shown back on the day, above the workout, before she starts. never after: it is there to get somebody to the gym, not to congratulate them. the five suggestions are all reasons that are their own payoff, which is the point of the question rather than a copywriting preference. no "lose 10 lb"
- **how long you rest** is seconds, and the words describe the number. 1:30 means the timer counts 90, on every lift
- **the week is not asked here.** her own lo-fi testing found goal-first tested badly: people want to log a workout before they commit to anything, and asking a beginner which days they will train before they have trained once asks for a promise they have no basis to make. the app picks three days, spread out, starting today, and offers the real week after the first finished workout
- answering once is answering for good, and skipping every question is still an answer: a profile with nothing in it is what stops the app asking again tomorrow

## the home screen

it has two faces, and which one you get is the one decision `Home.shape` makes.
rebuilt in November as **the day, then the proof**: the day's name and the one
action at the top where the thumb is, and everything under it evidence. the
complaint it answers is that the screen was bland, which it was because it was
underfed: a date, a day name, two lifts, two buttons, seven circles and a bull,
with the bottom half of the phone empty

then **cut down in december**, after testing. a tester opens the app for one of
two things, logging a session or checking his progress, and Today had six
things to tap for those two jobs. now it has one button for each: the orange
Start, and one quiet card for how it is going that opens Progress. everything
that went already had a home somewhere else, so nothing was lost, it just
stopped being on the screen she opens every day

- **before you have agreed to a week** the headline is "Your first workout" and the one action is a quick workout, with the words `No plan needed. Pick a lift, log it, pick the next one.` under it. this is the 2023 interview finding, confirmed in the 2026 walkthroughs: people log a workout before they will set anything up. the week is one tap away on the empty lifts card and nowhere else
- **after** it is the day's plan and a Start workout button, and that is the only button above the card. a different workout is Start, then swap or add from the 1/2 menu. the quick workout is still the one action on the first run, and one of the choices behind Train anyway on a rest day
- **the day is re-read at midnight and on every return to the app**, because `Date.now` is not observable: a phone left on the counter overnight would otherwise open on yesterday, offering a workout on a rest day
- **on a day she did not pick** it is a rest day: the sleeping bull, `Rest is part of the training.` under the headline, no lifts card, and Train anyway as a ghost. a day off is not a locked door, it just does not get the orange button. before this the app named a workout every day of the week, which the launch screen would have contradicted one tap earlier
- **once today is logged** there is no orange action at all. inventing "log another set" for somebody who has already finished argues against the app's own point, which is that turning up was the job
- **this week** is seven circles under the action: filled for a day you showed up, ringed for today, outlined for a planned day still to come, quiet for a planned day already gone. absence, not failure. a workout you walked out of after two sets still counts, one opened and left empty does not
- **the date line** reads `WEDNESDAY, NOV 11 · WEEK 5`, counted from the day she signed up rather than from January. `Change` used to sit on the right, into the week. the profile changes the week too, and a week is changed about once a month, so it was a button for a rare job on the screen for the daily one
- **one card** holds the workout: every lift with the weight she will actually put on the bar (`3 × 8 · 147.5 lb`), and Start workout inside the same box. they used to be two blocks with a gap, which read as a list and then an unrelated orange button. the weight is the reason to read the plan at all
- **the progress card** is the week's seven circles and, once she has one, the goal as a bar and a percentage, in one outlined box. the whole box is one button into Progress. outlined and not filled, because nothing in it asks for anything. before anything is logged there is nothing on Progress to open, so until then it is just the week, to look at. `progress-card` in the tests
- **the goal** is set and changed on Progress now, not here. `Set a goal` stood in for it on Today until december, which made a screen about today ask about eight weeks from now
- **last time** used to name the last day she trained and her best set on it, as a row that opened that day. it went in december: Progress opens every day she trained from the month grid, and the card already answers "am i actually doing this"
- **today's lifts** used to sit directly under the day's name, because what you are about to lift belongs under the headline that names it. on the first run that card is the offer to build a week instead, and it stays at the bottom there: with no plan yet, the reason comes first and the plan is the thing at the end
- **the bull** is on the home screen every day, not only the first: a welcome under the headline on the first run, and at the end of the screen once there is a plan to read first. he is quiet, with nothing to say, and he is not there on a day already logged, where the finished card has him cheering
- **you work out because** is not on this screen any more. it moved to the launch screen, under whether today is a workout day or a rest day, and it is changed from the profile. the dim line under the headline is now only the greeting on the day she signed up

## the launch screen

the app opens on whether today is a workout day or a rest day, with her reason underneath it. a launch screen has to show something, and these were the two candidates: her reason, or the day's shape. the day's shape won the headline, because that is what she opened the app to find out, and the reason reads better there than on the home screen anyway, since the moment she is deciding whether to go is the moment it does any work

- four things it can honestly say: **workout day**, **rest day**, **done for today** when she has already turned up, and **up to you** before she has agreed to a week, because until then no day is a rest day. "a rest day" is never printed about a day she never chose
- turning up outranks the day it was: train on a rest day and it says done for today, not rest
- a rest day gets a second line, `Rest is part of the training.`, because "Rest day" on its own reads like a telling-off
- the first run never sees it. there is nothing true to put on it before she has told the app anything
- it reads `Home.shape`, the same answer the home screen behind it draws, so the two cannot drift apart. the test that says so out loud is `testARestDayReadsTheSameOnBothScreens`
- 1.9 seconds, and a tap goes straight through. it scrolls, because at the largest accessibility text size a fixed stack cut the headline to `Workout...` and her own sentence off halfway. `-uitest-hold-opening` holds it up so a test can read it, while every other suite skips it with `-uitest-skip-opening`
- the bull is the only thing that moves. he falls in speeding up, stops dead when his hooves reach the floor, squats as he takes his own weight for a tenth of a second, then comes slowly back up. the squash is anchored to the bottom of the image, which on all four mascot PNGs is exactly the hoof line, and it is damped sideways rather than equal and opposite, because a face that widens as much as the body shortens reads as rubber
- liquid here is a way of moving, not a material: nothing on the screen is frosted, tinted or translucent, and the ground stays the app's own flat `#16181D`. what is borrowed is the weight and the never quite in step feel of one body arriving
- **centred, in the order it is read**: the day, him, her line. she picked this out of three layouts on 2026-11-11, against a left aligned one with the bull as scenery and one where her reason took the headline. the day wins the top because it is what she opened the app for, and her own sentence is last and quiet rather than the biggest thing on a screen she is looking at before deciding whether to go
- the words arrive as one piece, in a short settle that starts as his feet hit, both halves of them together even though he sits between them. a line at a time made four small events out of one short sentence and pulled the eye off the one thing worth watching. `you work out because` is gone from over her sentence too: the quotation marks already say whose it is
- reduce motion is not a slower version of it, it is a cross-fade. no keyframes run at all
- `-uitest-slow-opening` stretches the same curves over four times the clock, because he has landed before a test runner can take its first screenshot. it changes nothing she will ever see

## three places, and the bar at the bottom

ported from the web app, reasoning included. Progress sits in the middle, raised out of the bar, because the record is the reward: the place that proves you showed up is the one big target, and a flat tab either side is the only thing that makes the raised circle read as balanced

the bar is attached to each place's own scroll view, never to the navigation stack around it. that is what makes a workout a mode rather than a place: push the log screen and the bar is simply not there, because somebody between sets has one thing to do and three ways to leave is how a logging screen becomes a browsing screen

the web has two more tabs. the month lives inside Progress here rather than on a calendar tab, since on a phone "have i been going" and "which days did i go" are one question, and there is no crew on the phone yet. a tab that opens nothing is worse than a tab that is not there

- **progress** is the day she keeps turning up on as the headline, days this month and days in all, the month as a grid she can open a day out of and page back through, the comebacks counted, and a line for every lift she has done. nothing on it asks for anything and there is no orange on it
- **profile** is the three things the app knows: her name, her reason and her week, each changeable. no invented settings

## the week, agreed rather than assigned

seven days to tap, opening on the three onboarding placed for her, so the quickest honest answer is one tap on Save. `Schedule.hasBackToBack` names the tradeoff out loud rather than refusing the choice. offered from the empty lifts card on the first run, and from the profile forever after, because people's weeks change

under the circles the week now says **what each day is**, which is the half of a
week the circles never showed. `Split.labels` in the package names them, the
oldest and least clever answer there is: one day a week is a full body day,
three is push, pull and legs, four repeats upper and lower. a split invented by
an app is a split nobody can look up

- **lifts belong to the workout's name, not to the weekday.** two Mondays called Push day are one decision, so editing one edits both, and the screen says so rather than letting her find out
- **renaming takes the lifts with it.** she renamed the day, she did not empty it
- **adding or dropping a day keeps everything she has already decided**, including workouts that are not on this week's days any more
- the day editor edits the week screen's copy, not the saved profile. the week has one Save and the workout is part of the week, and the copy is read from the profile once, on open: rebuilding it from the saved week on every tap threw away a workout she had just edited
- **a guess is allowed to be reconsidered, a decision is not.** until she has saved a week or opened one of its days, what is on screen is the app talking to itself, so cutting the suggested three days to one gives her a full body day rather than the push day it had got as far as naming. after that it is hers and it is kept

## the goal

one lift, one number, one date. `Goals` in the package does the arithmetic and
`Profile.goal` holds it; the screen asks three questions and no more, because
anything else on it is another chance to put the whole thing off

- **how far along it reads is measured from where she started**, and the starting weight is written down the day she sets it rather than worked out again later. somebody who opened at 100 lb, is at 150 now and sets a 200 lb goal should open at 0%, not at 50%: a goal that congratulates her for last year is not a goal
- a target is suggested about a tenth above her best, rounded onto plates she owns, rather than a round 200
- bodyweight and held lifts are kept out of the picker. "200 lb plank" is not a sentence
- it reads the same on Today (a bar and a percentage in the progress card) and on Progress (the full row with the distance under it), from the same arithmetic. a goal that reads one way in one place is two goals

## the record, and the day behind it

the web app's progress page is twelve weeks as a lattice, seven rows by twelve
columns. this is not that, and the difference is the phone: a cell in a twelve
week lattice is about twenty points wide, which is a picture you can read and
not a thing you can tap. the month grid is the same argument at a size a thumb
can hit, and every day she trained on opens

- **one attendance picture, not two.** the month grid pages back a month at a time and never forward, because there is nothing in next month to look at. the tile above it still means this month however far back the grid has been paged
- **a trained day opens that day.** `DayView` is a receipt: every session on it, what time it started, how long it ran or that she left it open, and the sets per lift.
- **the headline is a fact about her, when there is one.** `Insight.reliableWeekday` stays quiet under six days of history or three on the same weekday, because two Wednesdays is a coincidence and an app that calls it a pattern is the kind that congratulates you for one jog. once it is real it takes the headline and the counts go back to being counts
- **days, not sessions.** two workouts on one Wednesday is one Wednesday she turned up on
- **comebacks are counted, and the reason is said once.** coming back after a real break is the harder skill and nothing else in the category counts it. a comeback is two or more workouts she meant to do and did not, read against the week she agreed to rather than a fixed number of days: once a week is two weeks away and back on the third, three times a week is a week off, six times a week is four days. the web counts any gap of seven days or more, which calls somebody who trains every sunday, on schedule, never missing, a comeback every single week. three days a week happens to land on that same seven day threshold, so the parity fixture is still checked there and the divergence is pinned in ComebackTests. it is her cadence that is read, never which weekdays she picked, so somebody on a three day week who only manages two is under-training rather than coming back. agreed to, not suggested: onboarding writes three days in before she picks any, and reading those would hold her to a week she never chose. the week she keeps now judges all of her history, so changing it re-reads every old gap. that is the decision: people get busier and goals change, and somebody who has come down from six days a week to two has a different idea of what a break is
- **the grid says what its colours mean.** green is trained, cyan is a comeback, ringed is today. the comeback was a cyan ring around a green cell until a still showed it was not a difference anyone could see at 34 points. a missed day looks like any other empty day, which is the whole point: absence, not failure
- **a lift is a line, not a number.** `Lifts.track` takes her heaviest finished set per day, oldest first, one point a day: three working sets at the same weight are one answer, not three. the card header carries where she is now and what she has added, and the line is left unlabelled along the bottom, since you train when you train and evenly spaced points are already a small lie
- unfinished sessions count on the lines. a set she did and logged happened whether or not she tapped the end of the workout, and dropping those days would put gaps in the line on exactly the days she was fighting for it

## where a lift opens, and why

the rules package is wired into the app (`HabitaBull/Progress.swift` is the only place that translates between the two). a lift no longer comes back as a copy of last time: it comes back as what the rules say to do next

- cleared every rep of every set, and it opens one increment heavier: "Up 2.5 lb. You earned it."
- missed some, and it holds: "Same weight. Own it this time."
- three hard sessions in a row, and it backs off 10%, snapped to a weight you can load, and never below the lightest the equipment goes: an empty bar is 45 and there is nothing under it. without that floor, 10% off 10% off 10% walks a compliant lifter from a 45 lb deadlift to 17.5 lb in six weeks, which is the longitudinal test's own finding
- at the floor it says so instead of pretending: "This is as light as it loads." the cut also rounds down rather than to the nearest plate, because 10% off 12.5 lb is 11.25, which is nearer 12.5, so the old version announced a cut and moved nothing
- a lift with no weight asks for longer or for more reps instead
- never done it, and it starts light from your level, not from zero

two rules of the join, both pinned by tests. the open workout is never part of its own history, or the first set you log would decide the rest of that same lift. and "did she clear it" is judged against the number of sets she is actually doing: she settled at two sets of curls, and judging that against a new lifter's three made every perfect session read as a miss, so the weight would never have moved again

what Today previews before you start is the same call the workout is built from, so the card and the workout cannot disagree

## one number, three meanings

a set stores a weight and a count. the count is **reps** on a squat, **seconds** on a plank, **minutes** on a treadmill. the lift decides which: `LoggedExercise.counted` reads the library's `hold` and `cardio` flags, and every screen asks it instead of guessing

- it reads as "8 reps", "30 sec", "20 min", and the stepper above it is labelled to match
- reps step by one, because six pull-ups is a number people have. seconds and minutes step by five, because nobody holds a plank for thirty-one
- a lift the library has never heard of counts reps rather than guessing

guessing is how a plank came to be planned for twelve of something nobody could name: the library said hold and the number beside it was 12, the accessory rep count. one place decides now, and two tests hold it there

## timing a hold or a run

a lift counted in seconds or minutes gets **Time it** under its stepper: a
stopwatch, so somebody face down on a mat does not have to remember how long
she held it. the rules are the rest timer's, read the other way round

- **Start is her press, not the screen opening.** getting down into a plank takes a few seconds, and they are not the plank
- **it counts up, towards the number she was aiming at.** the target is whatever the stepper said when she opened it, which is the plan unless she changed it. the ring fills to it, and reaching it is one buzz, the chime and `That's 30 sec. Stop whenever you're done.`
- **it never stops by itself.** whatever she holds past the target is hers too, and it is logged
- **Stop fills in the number, and Log set still logs it.** a clock left running while she got up off the mat can be put right first, and every set goes through the same door
- **the number logged is the number on the clock.** 0:37 is 37 seconds, never the 38 that rounding the raw time would give. cardio is the clock to the nearest minute, so 19:58 is the twenty minutes it was
- **under the shortest set is a false start.** under 5 seconds or 5 minutes nothing goes in and the stepper keeps what it had, and so does Cancel. over the longest it is the longest, which is what the stepper does with a typed number anyway
- **a hold keeps the screen awake and a run does not.** a phone on the floor locks itself at thirty seconds, which is exactly when she wants to see it. a phone in a pocket with the screen held on is a phone pressing Stop by itself
- **a run gets an alert at its target, a hold does not.** a run is done with the phone locked, where the alert is the only thing that can tell her. a hold is done with the app open, where iOS shows no banner and the chime does the job. its own id, `hold`, so it can never touch the rest alert
- **it survives the app closing.** the start time is saved with the workout as `Session.clock`, the same way a running rest is saved as when it ends, so reopening the workout puts her back on that set with the clock still running, the minutes the app spent closed counted. a run done with the phone locked in a pocket is exactly when iOS is likeliest to close the app. it starts on a whole second, rounded up, because the file keeps times to the second and a restored clock should never read more than she held
- **a saved clock is let go when its set stops being that set**: Stop, Cancel, finishing the workout, taking a lift out (every lift after it moves up one), swapping the lift, dropping the set it was timing, or that set getting logged some other way. a clock on a set she is re-timing after logging it is not saved at all, because a correction she has not finished is not a fact about the workout
- `Stopwatch` holds the numbers with no screen around them, and StopwatchTests asks it what stopping at 37 seconds puts in the set, RunningClockTests what the workout keeps, and TimingTests drives a plank through the real log screen, killing the app halfway through one

still open:

- **there is no Lock Screen countdown for the stopwatch yet**, the way there is for rest
- **cardio never progresses on its own.** inherited from the web app and worth deciding rather than keeping by accident. it keeps the incline you set and leaves the time to you. every other lift climbs when you clear it

## testing

people tested it over break. names left out on purpose, this repo is public

**tester 1: 21, lifts, also plays basketball**

- **the home screen has too many buttons.** when he opens the app he is doing one of two things: logging a gym session or checking his progress. everything else on Today was in the way of those two
- **he went looking for a basketball part.** there isn't one and there won't be: it is a habit app for lifting, not a sports tracker. read as a framing problem, not a feature request, because nothing on the first screen said lifting. "HabitaBull" says habit and bull

**what changed because of it**

- **Today was cut down to the two jobs.** see "the home screen" above for what went and where each thing lives now. three layouts (a, b and c) were built and compared side by side first, and option b is the one in the app
- **the first screen says what the app is for**: `A lifting log for the gym habit.` under the name, before it asks anything. wording only. `OnboardingTests` checks it is there
- no new features. my plan said no new features after dec 1, only fixes from testing, and these are the fixes

**still open**

- **nobody who doesn't already go to the gym has tested it yet**, and that is who a habit app is for. everyone so far already lifts. a friend who is just starting is next, and the part to watch is the first run: three questions, "Your first workout", then a quick workout with no plan
- **the 2023 interviews are still the only beginners in the research.** six in person, three groups (used an app and stopped, using one now, never used one). the habit findings in this app come from them, not from this round

## running it

- open `HabitaBull.xcodeproj` in xcode and run on any iphone simulator, or on a phone
- the rules on their own, in about three seconds: `cd HabitaBullKit && swift test`
- the rules also run on linux with a swift toolchain from swift.org, which is how a cloud session with no mac checks them. the app itself needs xcode
- everything, rules and screens and the ui suites, about nine minutes:

```
xcodebuild test -scheme HabitaBull \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

- the simulator name has to be one `xcrun simctl list devices available` actually
  prints. a name that is not installed fails with "unable to find a device
  matching the provided destination specifier" before a single test runs, which
  reads like a broken build and is not one
- the build that ships is a different one. running from xcode is a debug
  build; testflight and the app store take an archive. check it still makes
  one, since nothing else does:

```
xcodebuild archive -scheme HabitaBull -destination 'generic/platform=iOS' \
  -archivePath /tmp/hb.xcarchive CODE_SIGNING_ALLOWED=NO
```

  it should end `** ARCHIVE SUCCEEDED **`, and
  `/tmp/hb.xcarchive/Products/Applications/HabitaBull.app/PlugIns` should hold
  `RestWidget.appex`, or the rest countdown is not in the build
- read the `Failing tests:` block at the very end, not the per suite counts. if
  the runner crashes or times out, xcodebuild prints "restarting after
  unexpected exit, crash, or test timeout", silently skips the test it died on,
  and every suite still reports `0 failures`. the executed total drops and
  nothing else says so, so check it against the number of `func test` methods.
  the usual cause is something else driving a simulator at the same time: one
  ui run at a time on this machine
- the ui suites drive a real simulator and seed themselves through launch
  arguments, so they never touch a real phone's data and never need the clock
  faked. eleven of them, in three groups. state: `-uitest-reset` wipes and is
  the switchboard the rest hang off, `-uitest-onboarded` skips the three
  questions, `-uitest-noweek` leaves the week unagreed, `-uitest-restday` puts
  today outside the week. history: `-uitest-history` is a few weeks,
  `-uitest-pattern` is months with a comeback in it, `-uitest-weekly` is the
  once a week person and sets her week as well as her past. timing:
  `-uitest-skip-opening`, `-uitest-hold-opening` holds it thirty seconds,
  `-uitest-slow-opening` stretches the same curves four times longer for
  stills, and `-uitest-hold-beats` keeps a confirmation up for thirty seconds
  because an accessibility snapshot can outlast the beat and the suite was
  losing that race. they are read in `SessionStore` and `Profile` for the data,
  and in `HabitaBullApp`, `Opening` and `Confirmations` for the timing.
  `grep -rhoE '"-uitest-[a-z-]+"' HabitaBull/ | sort -u` lists every one, and
  note the inner hyphens: a pattern of `[a-z]+` misses four of them

## plan

- ~~real gym test, then fix what it finds~~ done, see testing. still to do: a tester who doesn't already go to the gym
- the planner, the calendar and the progress lines are in. photos are what the App Store version still adds

## sources / AI assistance

- behavior, wording, exercise list and art come from my [HabitaBull Lifting](https://github.com/wl3512-lab/habitabull-lifting) web app
- [Barlow](https://github.com/jpt/barlow) fonts, SIL Open Font License, in `licenses/`
- Claude (Anthropic) wrote the Swift code from November 5, 2026. I reviewed and tested it, chose the changes from v1, and am learning how it works. AI-assisted work

open `HabitaBull.xcodeproj` in Xcode, iOS 18+
