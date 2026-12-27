# 001: Shared module and app shell

**Status:** done. The app builds and its text comes from Kotlin, but nobody has seen it running yet

## Purpose

Prove the whole chain works before moving any real code: Kotlin compiles for Android and Apple
platforms, Swift can call it through Swift export, and CI checks both on every pull request.

## Scope

- Kotlin upgraded from 2.4.21 to 2.5, in its own pull request before the rest.
- A `shared` Kotlin module with one placeholder function and one test.
- A SwiftUI app for iPhone and iPad that shows the text returned by that function.
- An Xcode project generated from `iosApp/project.yml`.
- SwiftLint for the Swift code.
- CI for the shared tests, the Android app and the iOS app.

Not in scope: moving existing Kotlin, IPtProxy, a macOS app, or using `shared` from the Android app.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Minimum version | Android 8.0 (API 26), unchanged | 18 |
| Receives `shared` as | A Gradle library, from feature 2 | A Swift module built during each Xcode build |
| Built on | Linux CI | macOS CI |

## Acceptance criteria

1. No existing Kotlin source file changes, except where Kotlin 2.5 no longer compiles it.
2. The Android app builds with Kotlin 2.5, and the existing lint checks pass.
3. The same shared test passes on the JVM and on the iOS simulator.
4. `xcodegen generate` followed by an Xcode build succeeds on a clean checkout, with no manual steps.
5. The app supports iPhone and iPad, with iOS 18 as the minimum version.
6. The app shows text that comes from Kotlin, not from Swift, through Swift export.
7. `shared` also compiles for macOS on Apple silicon, and its test passes there. No macOS app is built.
8. `.xcodeproj` is not committed.
9. `iosApp/README.md` explains how to build the app.
10. Findings, including any problem caused by our Gradle and AGP versions, are added to
    [platform-limits.md](../platform-limits.md).
11. SwiftLint runs in CI with its default rules, checks only `iosApp/`, and fails the build on any
    violation. Kotlin keeps using ktlint.

## Decisions

Approved with this spec, and recorded in [decisions.md](../decisions.md):

- **Swift export (12):** still in Beta. If it blocks us, we fall back to Objective-C export and record why.
- **Compiling for macOS (11):** catches iOS-only dependencies from the first day.
