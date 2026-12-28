# 002: Models, utilities and snapshot tests

**Status:** approved. Android snapshots, models and utilities are done. iOS snapshots are in progress: iOS 26 runs
in CI and on the Mac, iOS 18 only on the Mac, and iOS 27 is missing

## Purpose

Move the first real Kotlin into `shared` and use it from both apps. Add snapshot tests, so CI shows
what both apps look like and catches screens that change by accident.

## Scope

Delivered as three code pull requests.

**1. Android snapshots**, first, so they can show whether moving code changes a screen

- Use Google's Compose Preview Screenshot Testing, on Linux, with no emulator.
- Snapshot the home, settings, statistics and about screens, using fixed data.

**2. Models and utilities**

- Move `AppConfig`, `BatteryState`, `Capacity`, `NetworkState`, `SnowflakeConfig`, `StatsInstant`,
  `convertToBytes` and `PublishFlow` to `shared`, keeping their packages.
- Move the `convertToBytes` test too, so it runs on every platform.
- The iOS app shows a value from a moved model, and `sharedModuleStatus()` is removed.

**3. iOS snapshots**

- Use `swift-snapshot-testing`, in the test target only.
- Snapshot the iOS screen on iPhone and iPad, in light and dark mode.
- Keep separate images for iOS 18, 26 and 27, because system controls look different in each.
- Run iOS 26 in the existing macOS job, and offer its images as a download. Run all three on the owner's Mac.

Not in scope: `DayStats`, which needs Room and `java.time` and moves with feature 4.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Uses the moved code through | A normal Gradle dependency, same imports as today | Swift export |
| May lose on the way | Compose treats classes from other modules as unstable, which can cause extra redraws | Default arguments and generic types |
| Snapshots run on | Linux, drawn without a device | macOS, in an iOS simulator |

## Acceptance criteria

1. Moved files keep their content. The test may change its imports. Any other change is recorded in
   [platform-limits.md](../platform-limits.md).
2. Android files that use the moved code don't change. The app builds and passes lint, tests and the
   Android snapshots recorded before the move.
3. The moved test passes on the JVM, macOS and the iOS simulator.
4. A Swift test uses every moved model and `convertToBytes`. What Swift can't use is recorded as a finding.
5. Snapshots cover the four Android screens, and the iOS screen on iPhone and iPad in light and dark
   mode. A visible change fails CI.
6. The app builds and its snapshots pass on iOS 18, 26 and 27. The exact simulators and versions are listed
   in `iosApp/README.md`, and iOS 26 uses the same ones in CI and on the Mac.
7. When a snapshot fails or is missing, CI offers the new image for download.
8. Snapshot tests add no second macOS job, and use only free standard runners.
9. One documented command per platform runs the same tests locally.

## Decisions

Recorded in [decisions.md](../decisions.md): `swift-snapshot-testing` for iOS (15), Google's Compose tool
for Android (16), and iOS versions as part of the snapshots (17). If the Android tool proves unstable while in alpha, we remove it and record why.
