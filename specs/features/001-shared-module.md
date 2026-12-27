# 001: Shared module and app shell

**Status:** waiting for approval

## Purpose

Prove the whole chain works before moving any real code: Kotlin compiles for Android and Apple
platforms, Swift can call it, and CI checks both on every pull request.

## Scope

- A `shared` Kotlin module with one placeholder function and one test.
- A SwiftUI app for iPhone and iPad that shows the text returned by that function.
- An Xcode project generated from `iosApp/project.yml`.
- CI for the shared tests, the Android app and the iOS app.

Not in scope: moving existing Kotlin, IPtProxy, a macOS app, or using `shared` from the Android app.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Minimum version | Android 8.0 (API 26), unchanged | 17 |
| Receives `shared` as | A Gradle library, from feature 2 | A static framework built during each Xcode build |
| Built on | Linux CI | macOS CI |

## Acceptance criteria

1. No existing Kotlin source file changes.
2. The Android app builds, and the existing lint checks pass.
3. The same shared test passes on the JVM and on the iOS simulator.
4. `xcodegen generate` followed by an Xcode build succeeds on a clean checkout, with no manual steps.
5. The app supports iPhone and iPad, with iOS 17 as the minimum version.
6. The app shows text that comes from Kotlin, not from Swift.
7. `shared` also compiles for macOS on Apple silicon, and its test passes there. No macOS app is built.
8. `.xcodeproj` is not committed.
9. `iosApp/README.md` explains how to build the app.
10. Findings, including any problem caused by our Gradle and AGP versions, are added to
    [platform-limits.md](../platform-limits.md).

## Decision needed

Criterion 7 is a proposal (question A in [decisions.md](../decisions.md)). It catches iOS-only
dependencies from the first day, and makes CI slightly slower. Approving this spec accepts it; to
decline, ask for the criterion to be removed.
