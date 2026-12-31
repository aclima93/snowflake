# 016: iOS widgets

**Status:** in development. The owner asked for code before the spec, and still has to confirm decisions 70 to 73

## Purpose

Show whether Snowflake is running, and what it did today, without opening the app.

## Scope

- One widget in four sizes: small and medium for the Home Screen, round and rectangular for the Lock Screen.
- It shows if Snowflake is on, what it is doing and today's connections. The medium one adds today's traffic.
- The icon is the app's snowflake, with a slash across it while Snowflake is off, as in the Mac's menu bar. It is
  generated from Android's icon (decision 52).
- When Snowflake is on but not running, it says so: "Waiting to run", or "Open the app to help" if "Run in the
  background" is off.
- Tapping it opens the app.
- The app saves a small copy of its state for the widget and asks iOS to draw it again. The widget has no Kotlin code
  and can't read the app's own data.
- When the app closes, it asks iOS for a moment to stop the proxy and update the widget.

Not in scope: turning Snowflake on or off from the widget, the large sizes, the Apple Watch and macOS, which has a menu
bar icon.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Shows that it is running | Notification, only while it runs | Widget, always there once the person adds it |
| Appears by itself | Yes, if notifications are allowed | No |
| Up to date | At once | At once while the app is open. When it is closed, only when the proxy starts or stops, and iOS can delay it |

## Risks

- If the app crashes while the proxy runs, the widget says that it is running until the app opens again.
- iOS limits how often a closed app can update a widget, so the number of connections can be some minutes old.
- A widget on the Lock Screen shows other people that this phone has Snowflake. Only people who add it have it.

## Acceptance criteria

1. The widget shows the right state after turning Snowflake on or off, and after closing the app.
2. It never says that Snowflake is running after the app closed normally.
3. At midnight, today's numbers go back to zero without opening the app.
4. Every text is translated, and long ones fit.
5. Snapshots show every state and size, in light and dark.
