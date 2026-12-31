# 018: iOS notification while the proxy runs

**Status:** in development. The owner asked for code before the spec, and still has to confirm decisions 77 to 79

## Purpose

Say that Snowflake is running while the app is closed, like Android's notification.

## Scope

- During a background run, a notification says "Looking for someone to help circumvent censorship…" or how many people
  Snowflake is helping. The texts and translations are Android's.
- It appears when the proxy starts, changes when people connect or leave, and goes away when the run ends.
- It is quiet: no sound, and the screen stays off.
- There is none while the app is open, because the screen already says it.
- Tapping it opens the app.
- iOS asks the person for permission the first time that Snowflake and "Run in the background" are both on while the app
  is in memory, also from the switch in Control Center. If they say no, everything else works the same.

Not in scope: Android changes, and macOS, which has a menu bar icon.

## Options

| | Local notification | Live Activity |
|---|---|---|
| Can start in a background run | Yes | No, only while the app is open or from a switch or button |
| How long | As long as the run | Up to 8 hours, then the person has to open the app |
| Between runs | Nothing | Stays on the screen, saying that Snowflake is waiting |
| Asks for permission | Yes | No |
| Code | About 100 lines, with Android's texts | A new design for the Lock Screen and the Dynamic Island |

On the iPad we measured, the proxy ran 16% of the time. A Live Activity would say "waiting" for the rest, which the
widgets already do.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Shown while | The proxy runs | The proxy runs in the background |
| Can be dismissed | On Android 13 and later | Yes, but it comes back when the number of people changes |
| Permission | Needed since Android 13. The app never asks, so people have to find it in the system settings | Asked when Snowflake is turned on |
| If not allowed | The proxy still runs | The same |

## Risks

- iOS ends a run when the person picks up the device, so most people will rarely see it. It is most useful on a device
  that charges in sight.
- With runs about every half hour, some people may find it annoying. They can turn it off in the Settings app.
- If the app crashes during a run, the notification stays until iOS opens the app again.

## Acceptance criteria

1. The notification appears during a background run, with Android's texts, and never while the app is open.
2. It is gone before iOS freezes the app at the end of the run.
3. A notification left from a run that ended badly goes away when the app starts again.
4. iOS asks for permission once, and only after Snowflake is turned on.
5. A real device shows it during a real background run, because the simulator has none.
