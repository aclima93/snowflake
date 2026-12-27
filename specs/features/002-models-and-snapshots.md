# 002: Models, utilities and snapshot tests

**Status:** waiting for decisions

## Purpose

Move the first real Kotlin into `shared` and use it from both apps. Add snapshot tests, so every pull
request shows what the iOS app looks like without anyone needing a Mac.

## Scope

Delivered as two code pull requests.

**1. Models and utilities**

- Move `AppConfig`, `BatteryState`, `Capacity`, `NetworkState`, `SnowflakeConfig`, `StatsInstant`,
  `convertToBytes` and `PublishFlow` to `shared`, keeping their packages.
- Move the `convertToBytes` test too, so it runs on every platform.
- The iOS app shows a value from a moved model, and `sharedModuleStatus()` is removed.

**2. Snapshot tests**

- Snapshot the iOS screen on iPhone and iPad, in light and dark mode.
- Run them in the existing macOS job, and offer the images as a download.

Not in scope: `DayStats`, which needs Room and `java.time` and moves with feature 4, and Android snapshots.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Uses the moved code through | A normal Gradle dependency, same imports as today | Swift export |
| May lose on the way | Compose treats classes from other modules as unstable, which can cause extra redraws | Default arguments and generic types |
| Snapshot tests | Not yet, see question H | From this feature |

## Acceptance criteria

1. Moved files keep their content. The test may change its imports. Any other change is recorded in
   [platform-limits.md](../platform-limits.md).
2. Android files that use the moved code don't change, and the app builds and passes lint and tests.
3. The moved test passes on the JVM, macOS and the iOS simulator.
4. A Swift test uses every moved model and `convertToBytes`. What Swift can't use is recorded as a finding.
5. Snapshots cover iPhone and iPad in light and dark mode, and a visible change fails CI.
6. CI and local runs use one fixed simulator model and iOS version, stated in `iosApp/README.md`.
7. When a snapshot fails or is missing, CI offers the new image for download.
8. Snapshot tests add no second macOS job, and use only free standard runners.
9. One documented command runs the same tests on a Mac.

## Decisions needed

Details are in [decisions.md](../decisions.md).

- **G: Which snapshot tool?** Proposed: `swift-snapshot-testing`.
- **H: Android snapshots too?** Proposed: later.
