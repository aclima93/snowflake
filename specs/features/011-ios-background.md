# 011: Running in the background on iOS

**Status:** in development. The owner settled its decisions (32 and 35 to 37). Criteria 2, 5 and 6 still need a real device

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

Not in scope: the settings screen, Android changes and macOS.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Who decides when | The app, every 2 hours, if the rules are met | iOS. The app can only say "not before" |
| How long | As long as the rules are met, up to the system's limits | Minutes. It ends when the user picks up the device |
| App not opened for a while | Still scheduled, though Android may run it less often | Apple only promises to try if the app was used in the past week |
| Notification | Shown while running | None |
| User can block it | Battery optimization | "Background App Refresh" in the Settings app |

## Risks

- Runs may be too short or rare for many clients to connect. We can only find out by measuring on a real device.
- Apple describes these tasks as being for syncing and maintenance, so App Review could object to a proxy.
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
