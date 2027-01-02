# 010: macOS app

**Status:** in development. The owner settled its decisions (57 to 64, 93 to 95, 101 to 103)

## Purpose

Let people help from a Mac, where the proxy can run for as long as the computer is awake.

## Scope

- A native SwiftUI app for macOS 15 or later on Apple silicon. It is a second target in `iosApp`, with the same
  screens, texts, icon and shared Kotlin as the iOS app.
- One narrow window with the home screen. Settings, statistics and about open over it, as on iOS.
  Clicking on the home screen behind them closes them, as on an iPad. So do their close button and the Esc key.
- The logo and the three buttons are in the window's toolbar, beside the window's own buttons. From macOS 26, the three share a
  Liquid Glass bubble, and the button that closes each screen is made of glass too.
- The window always opens in front, with the app's menus in the menu bar, even if another app is in use.
- Only one copy of the app can be open for each person who uses the Mac. Opening another, such as the one in the
  `.dmg`, shows the window of the first one and closes the new one.
- Closing the window never stops the proxy, as on Android. Turning Snowflake off or quitting the app does.
- An icon in the menu bar, with a menu to turn Snowflake on and off, open the window, show the app in the Dock or not,
  and quit. The icon is the snowflake of the iOS icon as a stencil, which macOS draws in white or black to match the
  menu bar. While Snowflake is off, it has a slash across it. Both are generated from Android's icon too (decision 52).
- While the window is open, the app has the usual menus, which macOS fills and translates, with these items of its own:
  - **Snowflake:** About Snowflake, and Settings (⌘,). They open the app's own screens.
  - **View:** Statistics. **Help:** About, which opens the same screen as About Snowflake.
  - **Proxy:** Turn On Snowflake, or Turn Off Snowflake while it is on.
- The Dock icon is the iOS one. Clicking on it only brings the window to the front. It shows only while the window is open, or never if the person turns off "Show in Dock".
- "Run in the background" opens the app when the person logs in, without its window. On Android it also only makes the
  app start again by itself, and doesn't change what happens when the screen closes.
- "Unmetered network only" works as on iOS. So does "Charging only", but it only shows on a Mac with a battery. A Mac
  without one always counts as charging, also while it uses a UPS.
- The notice on the home screen doesn't ask people to keep the app open, and is the same with any settings.
- The proxy stops before the Mac sleeps. It starts again 5 seconds after the Mac wakes up, as on iOS (decision 50).
- While the proxy runs, the app asks macOS not to slow it down (App Nap), but lets the Mac sleep as usual.
- The app runs in Apple's sandbox, with permission to use the network and nothing else.
- Statistics and settings are part of the Mac's normal backups, such as Time Machine (decision 51).

Not in scope: publishing the app, Intel Macs, the panic button and Android changes.

## Android vs iOS vs macOS

| | Android | iOS and iPadOS | macOS |
|---|---|---|---|
| After closing the app's screen | Keeps running | Runs when iOS allows it, for about 5 minutes at a time | Keeps running |
| Shows that it is running | Notification | [Widgets](016-ios-widgets.md) and a [notification](018-ios-notification.md) | Menu bar icon |
| Turn it on or off without opening the app | Quick Settings tile | [Switch in Control Center](017-ios-control.md) | Menu bar icon |
| What "Run in the background" does | Starts the proxy every 2 hours, if it isn't running | Asks iOS for background runs | Opens the app when the person logs in |
| "Charging only" | Always shown | Always shown | Only on a Mac with a battery |
| Home notice | None | Says to keep the app open, with the conditions that are on | Says that closing the window changes nothing, and that sleep stops it |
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
| Below "Run in the background" | Open the app when you log in |
| Home notice | Snowflake keeps running when you close this window, and stops while your Mac sleeps. |
| Menu of the icon | Turn On Snowflake, or Turn Off Snowflake while it is on · Open Snowflake · Show in Dock · Quit Snowflake |
| Settings, below "Charging only" | Only run while your Mac is plugged in |
| Settings, below "Unmetered network only" | Only run if connected to an unmetered network like Wi-Fi or Ethernet |
| Settings, after changing how many people to help | Applies the next time Snowflake starts |
| Settings, the button below a login item that is off | Open System Settings |
| Home screen, while waiting for an unmetered network | It needs an unmetered network like Wi-Fi or Ethernet. · It needs a charger and an unmetered network like Wi-Fi or Ethernet. |
| Menus | About Snowflake · Settings… · Proxy |
| Proxy menu | Turn On Snowflake · Turn Off Snowflake |
| Settings, if the login item is turned off in System Settings | Snowflake is off in your Mac’s login items, so it won’t open when you log in |

They go in `iosApp/Translations`, with Portuguese first (decision 48). In the other languages, the ones that replace a
text of Android show Android's translation until they have their own.

## Risks

- macOS tells people when an app adds itself to the login items, and they can remove it in System Settings. The app has
  to show the real state and not only its own setting.
- "Run in the background" is on by default, so turning Snowflake on for the first time also adds the login item.
- With no window and no Dock icon, only the menu bar shows that the app is running. macOS can hide menu bar icons when
  there are too many. Opening the app again shows its window.
- Closing the lid puts a laptop to sleep, so laptops help less than desktop Macs.

## Acceptance criteria

1. The app builds and opens on macOS 15 or later, from the same project as the iOS app. No iOS or Android snapshot
   changes.
2. Two copies in different folders never stay open together, also when both open at the same time. After the first one
   quits or crashes, the other can open.
3. Closing the window doesn't stop or restart the proxy, with any settings, and removes the Dock icon.
4. The menu bar icon turns Snowflake on and off and shows which one it is, and the window shows the same state. With "Show in Dock" off, the app
   never shows in the Dock, also after it opens again.
5. Every item of the app's menus works, also when another screen is open. The Proxy menu names what it will do.
6. The app is a login item only while Snowflake and "Run in the background" are both on. Opened that way, it shows no window.
7. The proxy stops when the Mac goes to sleep, and starts again 5 seconds after it wakes up if the settings allow it.
8. Quitting the app stops the proxy.
9. The iOS app tests that don't need a device also run on macOS, in CI's existing macOS job. New shared rules have
   shared tests.
10. The four screens have macOS snapshots in light and dark mode, approved by the owner. The settings also have them
    without "Charging only".
