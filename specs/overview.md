# Overview

## Goal

Find out how far Kotlin Multiplatform (KMP) can take an existing Android app onto Apple platforms.
The app is the test case; the main result is a record of what KMP can and cannot do.
Learning Kotlin is not a goal.

## Targets

1. **iOS and iPadOS 18 or later**, in one app.
2. **macOS 15 or later on Apple silicon**, in a native app.

Android keeps working throughout.

## Shape

| Module | Language | Holds |
|---|---|---|
| `shared` | Kotlin | Models, storage, networking, proxy control, view models |
| `app` | Kotlin | The existing Android UI, background work, tile and notifications |
| `iosApp` | Swift | SwiftUI screens and as little else as possible |

Existing Kotlin moves into `shared` with as few changes as possible. Every forced change is a finding
and goes into [platform-limits.md](platform-limits.md).

`shared` must not depend on anything that exists only on iOS. Apple-specific Kotlin goes in code that
iOS and macOS share, and anything that can't work on both stays in the app.

## First version

The proxy runs while the app is open, and in the background when iOS allows it. The user can turn it on
and off, see connected clients and today's traffic, change settings, and see past statistics.

Not included: the panic button, a Control Center control and App Store release. TestFlight comes later.

## How we work

1. A spec of at most one page goes in `features/`, with acceptance criteria.
2. The repository owner approves it by merging its pull request.
3. Code follows in a separate pull request that meets the criteria.
4. Findings and decisions go back into these files.
5. A pull request that changes what a platform can do also updates the README, which always shows what
   works on Android, iOS and iPadOS, and macOS.

One pull request is open for review at a time. The next one can start as a draft. It becomes ready for
review once the owner has made its decisions and answered its questions.

## Planned features

1. [Shared module and app shell](features/001-shared-module.md)
2. [Models, utilities and snapshot tests](features/002-models-and-snapshots.md)
3. [Preferences and STUN servers](features/003-preferences-and-stun-servers.md)
4. [Statistics database](features/004-statistics-database.md)
5. [Proxy control](features/005-proxy-control.md)
6. [View models](features/006-view-models.md)
7. [iOS home screen with a working proxy](features/007-ios-home-screen.md)
8. [Settings](features/008-ios-settings.md), [statistics](features/008-ios-statistics.md) and
   [about](features/008-ios-about.md) screens
9. [Translations](features/009-ios-translations.md)
10. [macOS app](features/010-macos-app.md)
11. [Running in the background on iOS](features/011-ios-background.md), built right after feature 7
12. [Backups on iOS](features/012-ios-backup.md)
13. [iOS app icon](features/013-ios-icon.md)
14. [Accessibility](features/014-accessibility.md) of both apps
15. [Sharing the macOS app on GitHub](features/015-macos-release.md)
16. [iOS widgets](features/016-ios-widgets.md)

Smaller changes for later:

- On Android and iOS, the home screen says "You're helping bypass censorship" even while the settings keep the proxy
  stopped, for example without a charger. It should say what Snowflake is waiting for.
- The about screen's answer on how to get around censorship (`about_text4`) should be the same text on Android and iOS.
  It should cover Windows, macOS, Linux, Android and iOS, and link to
  [Tor's own page](https://support.torproject.org/tor-browser/getting-started/installing/), which has steps for all
  five and names Onion Browser for iOS. iOS then no longer needs its own version in `iosApp/Translations`
  (decision 45). The new text has to be translated again in every language.
- iOS can't turn Snowflake on or off outside the app, while Android has a Quick Settings tile. It also has no
  notification while it runs. Besides [widgets](features/016-ios-widgets.md), we want to explore these:
  - [Controls](https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system)
    are the closest to a Quick Settings tile. They are buttons and switches for Control Center, the Lock Screen and the
    Action button. They need iOS 18, which is already our minimum, and use the same framework as widgets.
  - [Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities)
    are the closest to the notification. They show on the Lock Screen and in the Dynamic Island, for up to 8 hours.

  None of them is likely to keep the proxy running, because iOS still decides how long an app runs in the background.
  First we have to find out if a switch can start the proxy, or has to open the app to do it.

The order can change as we learn.

## Test machines

Apple builds and tests run in CI, on GitHub's free macOS machines, which are often scarce, and on the
owner's Mac. The Mac has Xcode 26.6, JDK 25 and XcodeGen, and can install more iOS versions with Xcodes.
The same tests, including snapshots, must run there with the same command, plus the iOS versions CI
doesn't have. The Mac also builds and tests the Android app, but its images differ from CI's in a few pixels that
nobody can see, so the approved Android images still come from CI.
