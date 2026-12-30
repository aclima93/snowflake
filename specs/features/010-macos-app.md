# 010: macOS app

**Status:** proposed. The owner settled its decisions (57 to 63). One question below is still open

## Purpose

Let people help from a Mac, where the proxy can run for as long as the computer is awake.

## Scope

- A native SwiftUI app for macOS 15 or later on Apple silicon. It is a second target in `iosApp`, with the same
  screens, texts, icon and shared Kotlin as the iOS app.
- One narrow window with the home screen. Settings, statistics and about open over it, as on iOS.
- Closing the window never stops the proxy. Turning Snowflake off or quitting the app does.
- An icon in the menu bar, with a menu to turn Snowflake on and off, open the window, show the app in the Dock or not,
  and quit. The icon is the snowflake of the iOS icon as a stencil, which macOS draws in white or black to match the
  menu bar. It is generated from Android's icon too (decision 52).
- The Dock icon is the iOS one. It shows only while the window is open, or never if the person turns off "Show in Dock".
- The setting that is "Run in the background" on Android and iOS opens the app when the person logs in, without its
  window.
- "Unmetered network only" and "Charging only" work as on iOS. A Mac without a battery always counts as charging.
- The proxy stops before the Mac sleeps. It starts again 5 seconds after the Mac wakes up, as on iOS (decision 50).
- While the proxy runs, the app asks macOS not to slow it down (App Nap), but lets the Mac sleep as usual.
- The app runs in Apple's sandbox, with permission to use the network and nothing else.
- Statistics and settings are part of the Mac's normal backups, such as Time Machine (decision 51).

Not in scope: publishing the app, Intel Macs, the panic button and Android changes.

## Android vs iOS vs macOS

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| After closing the app's screen | Keeps running | Runs when iOS allows it, for about 5 minutes at a time | Keeps running |
| Shows that it is running | Notification | Nothing | Menu bar icon |
| Turn it on or off without opening the app | Quick Settings tile | Not possible yet | Menu bar icon |
| Can stop when the app's screen closes | Yes, with "Run in the background" off | Yes, with "Run in the background" off | No |
| Starts again after a restart | Yes, through WorkManager | When iOS allows it | When the person logs in |
| Device asleep | Can keep running | Only in background runs | Stops |

## What we tried

A throwaway version, not in the repository, answered whether this works:

- The shared Kotlin needed no changes. About 150 lines of Swift covered colors, power, the window and Mac controls.
- All 38 iOS app tests that don't compare images pass on macOS. They include starting and stopping the real Snowflake
  library inside the sandbox, with addresses where nothing listens.
- `BackgroundScheduler`, the shared interface that asks iOS for background runs, also fits opening at login.

Not tried: a real connection, the menu bar icon, opening at login and sleep.

## Texts that only macOS has

| Where | Text |
|---|---|
| Settings, instead of "Run in the background" | Open at login |
| Below it | Start helping when you log in to your Mac |
| Home notice | It keeps running when you close this window, and stops while your Mac sleeps. |
| Menu bar | Open Snowflake · Show in Dock · Quit Snowflake |

They go in `iosApp/Translations`, with Portuguese first (decision 48).

## Question for the owner

**Is "Open at login" the right name for that setting?** Recommended: yes. The app runs in the background either way, so
"Run in the background" turned off would say something that isn't true.

## Risks

- macOS tells people when an app adds itself to the login items, and they can remove it in System Settings. The app has
  to show the real state and not only its own setting.
- That setting is on by default, so turning Snowflake on for the first time also adds the login item.
- With no window and no Dock icon, only the menu bar shows that the app is running. macOS can hide menu bar icons when
  there are too many. Opening the app again shows its window.
- Closing the lid puts a laptop to sleep, so laptops help less than desktop Macs.

## Acceptance criteria

1. The app builds and opens on macOS 15 or later, from the same project as the iOS app. No iOS or Android snapshot
   changes.
2. Closing the window doesn't stop or restart the proxy, with any settings, and removes the Dock icon.
3. The menu bar icon turns Snowflake on and off, and the window shows the same state. With "Show in Dock" off, the app
   never shows in the Dock, also after it opens again.
4. The app is a login item only while Snowflake and "Open at login" are both on. Opened that way, it shows no window.
5. The proxy stops when the Mac goes to sleep, and starts again 5 seconds after it wakes up if the settings allow it.
6. Quitting the app stops the proxy.
7. The iOS app tests that don't need a device also run on macOS, in CI's existing macOS job. New shared rules have
   shared tests.
8. The four screens have macOS snapshots in light and dark mode, approved by the owner.
