# 016: iOS widgets

**Status:** in development. The owner asked for code before the spec, and still has to confirm
decisions 72 and 73

## Purpose

Show whether Snowflake is running, and what it did today, without opening the app. Turn it on or off from the Home
Screen.

## Scope

- One widget in four sizes: small and medium for the Home Screen, round and rectangular for the Lock Screen.
- Another with a switch right after the icon, in small and medium. Everything else is the same.
- Turning Snowflake on with the switch also opens the app, so the proxy starts at once. Turning it off doesn't.
- It shows if Snowflake is on, what it is doing and today's connections. The medium one adds today's traffic.
- The icon is the app's snowflake, with a slash across it while Snowflake is off, as in the Mac's menu bar. It is
  generated from Android's icon (decision 52).
- When Snowflake is on but not running, it says so: "Waiting to run", or "Open the app to help" if "Run in the
  background" is off.
- Tapping anything but the switch opens the app.
- The app saves everything that the widget shows as one small value in the App Group, each time something changes. The
  app's own files stay in its private folder.
- The new texts are in English and Portuguese. Until people translate them, as they do Android's, other languages show
  them in English.
- When the app closes, it asks iOS for a moment to stop the proxy and update the widget.

Not in scope: the large sizes, the Apple Watch and macOS, which has a menu bar icon.

## What we found

- With the shared Kotlin code, the widget used 25 MB in the simulator before drawing anything, and 13 MB without it. iOS
  allows about 30 MB, and drawing takes about 10. So the app tells the widget what to show.
- At first the widget read the app's files with its own Swift code (decision 70). That code had to know their formats,
  and iOS closes a suspended app that keeps a file locked in the App Group's folder. Only the app changes this data, so
  saving a copy for the widget is simpler (decision 89).
- Widgets can't show the system's switch, so ours is drawn to look like it.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Shows that it is running | Notification, only while it runs | Widget, always there once the person adds it |
| Appears by itself | Yes, if notifications are allowed | No |
| Up to date | At once | At once while the app is open. When it is closed, only when the proxy starts or stops, and iOS can delay it |

## Risks

- The widget shows what the app saved last. If the app misses a change, the widget is wrong until the next one.
- The app's files moved back to its private folder. Test versions installed before lose their newest settings and
  statistics. No version was published before.
- Before iOS 18.2 an action can't choose whether to open the app. There, the switch only changes the setting, and the
  proxy waits for the app or for a background run.
- If the app crashes while the proxy runs, the widget says that it is running until the app opens again.
- iOS limits how often a closed app can update a widget, so the number of connections can be some minutes old.
- A widget on the Lock Screen shows other people that this phone has Snowflake. Only people who add it have it.

## Acceptance criteria

1. The widget shows the right state after turning Snowflake on or off, and after closing the app.
2. It never says that Snowflake is running after the app closed normally.
3. At midnight, today's numbers go back to zero without opening the app.
4. The switch works with the app open, in the background and closed. It opens the app only when turning Snowflake on.
5. Every text can be translated, and long ones fit.
6. Snapshots show every state and size, in light and dark.
