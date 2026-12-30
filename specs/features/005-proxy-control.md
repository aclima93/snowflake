# 005: Proxy control

**Status:** proposed. The owner settled its decisions before the code, so merging the pull request approves both

## Purpose

Share how the proxy starts, stops and reports what it does, and prepare the iOS app to run it.

## Scope

- Move `SnowflakeManager` and `HomeViewModel` to `shared`, keeping their packages.
- Add the `SnowflakeProxy` interface to `shared`. Each app implements it with its own IPtProxy library:
  `AndroidSnowflakeProxy` in Kotlin and `AppleSnowflakeProxy` in Swift.
- Add `Dependencies` for Apple platforms, which creates the shared classes like the Android app does.
- Save data on Apple platforms in `Application Support/Snowflake`. Backups skipped it until
  [feature 12](012-ios-backup.md).
- Log only in debug builds on Apple platforms.

Not in scope: starting the proxy from the iOS app. No screen uses this yet, that is feature 7.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| IPtProxy | 5.9.0, a Java library from Maven | 5.9.0, an Objective-C framework from its Swift package |
| Calls IPtProxy | Kotlin | Swift |
| Where data is saved | The app's private folder | The app's private folder |
| Device backups | Included, in the Google account's backup | Included since [feature 12](012-ios-backup.md) |

## Acceptance criteria

1. Android starts the proxy with the same settings as before. The home screen snapshots don't change.
2. Shared tests cover starting, stopping, the 30 second wait before restarting, counting clients and
   saving traffic, on the JVM, macOS and the iOS simulator.
3. On the iOS simulator, Swift starts and stops the real library, and gets its events. The test uses local
   addresses, so it never joins the Tor network.
4. Preferences and statistics are saved in that folder.
