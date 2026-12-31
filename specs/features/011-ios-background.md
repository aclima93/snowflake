# 011: Running in the background on iOS

**Status:** in development. The owner settled its decisions (32, 35 to 37 and 50). Measured on an iPad for two
nights; criterion 6 asks for a few

## Purpose

Let the proxy help while nobody is using the app, as far as iOS allows.

## Scope

- The app asks iOS for a `BGProcessingTask`. iOS later opens the app silently, without showing anything, and the
  proxy runs until iOS ends the task or the rules no longer allow it.
- It asks when it opens, when a setting changes and at the start of each run, so runs can repeat. A new request
  replaces the previous one.
- It asks only while Snowflake and the saved "Run in the background" setting are both on. That setting is on by
  default, as on Android.
- The "Wi-Fi only" and "Charging only" settings are followed during the whole run, not only at the start.
- `ProxyRunner` holds all the rules. The app only passes on its requests to `BGTaskScheduler` and tells it whether
  the device is charging, because both exist only on iOS.
- The proxy only starts again 5 seconds after the app wakes up, for a background run or because someone opened it
  (decision 50). The home screen shows "Starting…" meanwhile. There is no wait if the proxy has not run since the app
  was launched.
- To measure this on a real device, debug builds write a diary of what happened. Release builds don't
  (see [`iosApp/README.md`](../../iosApp/README.md#background-runs)).

Not in scope: the settings screen, Android changes and macOS.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Who decides when | The app, every 2 hours, if the rules are met | iOS. The app can only say "not before" |
| How long | As long as the rules are met, up to the system's limits | Minutes. It ends when the user picks up the device |
| App not opened for a while | Still scheduled, though Android may run it less often | Apple only promises to try if the app was used in the past week |
| Notification | Shown while running | [The same](018-ios-notification.md) |
| User can block it | Battery optimization | "Background App Refresh" in the Settings app |

## Measured on a real device

An iPad mini with iPadOS 27.2.1, always charging and on Wi-Fi, with the app closed or in the background.

| | Before the 5-second wait | | With the wait | |
|---|---|---|---|---|
| | Night, 22:00 to 8:00 | 29 December 10:00 to 30 December 8:43 | Night, 22:00 to 8:00 | 30 December 9:40 to 31 December 9:30 |
| Runs | 20 | 46 | 20 | 48 |
| Time between starts | 30 to 31 minutes | 30 to 31 minutes, once 22 | 30 to 31 minutes | 30 to 31 minutes |
| Length of a complete run | 4 min 56 s | 4 min 56 s | 4 min 56 s | 4 min 56 s |
| Time with the proxy on | 1 h 34 min, 16% | 3 h 42 min, 16% | 1 h 37 min, 16% | 3 h 53 min, 16% |
| Clients connected | 13 | 52 | 10 | 43 |
| Crashes | 1 | 1 | 0 | 0 |

iOS ended every complete run itself, and the proxy stopped each time. With the wait, no run crashed. That is a good sign
but not proof, because only one of the first 46 did.

Before the wait, one run crashed 3 seconds after the proxy started. iOS opened the app again for the next run 30 minutes
later.

The crash was in the proxy's Go code. The report has no error message, but it fits a
[known Snowflake bug](https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/snowflake/-/issues/40590)
that is still in 2.15.5, the newest version. All starts share one count of free places. If work from before a stop ends
after the next start, it gives back a place that the new count never gave out, and the library closes the app.

iOS makes this more likely, because it freezes the app right after each run. The work that was left only ends when iOS
wakes the app, so the 30 seconds between a stop and a start don't help.

## Risks

- Runs may be too short or rare for many clients to connect. We can only find out by measuring on a real device.
- Apple describes these tasks as being for syncing and maintenance, so App Review could object to a proxy.
- The 5-second wait lowers the risk of that crash but can't rule it out. The proxy can take 20 seconds or more to
  give up on a client. Only a fix in Snowflake removes it.
- iOS can end a run in its first moments. Stopping IPtProxy that early can crash it, as described in
  `platform-limits.md`.

## Acceptance criteria

1. While both settings are on, exactly one request is pending. Turning either off removes it.
2. When iOS starts the task, the proxy starts without opening the app's screen first.
3. The proxy stops when iOS ends the task, Wi-Fi is lost, or the charger is unplugged with "Charging only" on.
   iOS is always told that the task has ended.
4. Opening the app during a background run keeps the proxy running, without a restart.
5. Shared tests cover the rules. A run started by hand on a real device covers the rest, because the simulator
   does not support background tasks.
6. The spec records how often and for how long iOS ran the proxy over a few nights.
