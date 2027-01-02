# 007: iOS home screen with a working proxy

**Status:** done

## Purpose

Let people run the proxy from an iPhone or iPad, and see what it does.

## Scope

- A home screen with the parts, order and colors of the Android one, built with Apple's own controls. It uses
  the Android app's font, logo and illustration.
- The buttons for about, statistics and settings are in the system's toolbar, in one group. From iOS 26 they share a
  Liquid Glass bubble. Older versions show plain icons.
- `ProxyRunner` in `shared` starts and stops the proxy. It runs while Snowflake is enabled, the app is open and
  the network is allowed. Android keeps using WorkManager.
- The saved "Wi-Fi only" setting applies, and it is on by default. Mobile data, personal hotspots and Low Data
  Mode count as metered.
- The screen stays on while the proxy is active and the device is charging, because locking the device stops it (decision 30).
- A notice explains when the proxy runs.

Not in scope: settings, statistics and about screens with their buttons (feature 8), translations (feature 9),
running in the background (feature 11) and an app icon.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Leaving the app | The proxy keeps running | The proxy stops, and starts again when the app opens |
| Coming back within 30 seconds | Nothing changes | "Starting…" until 30 seconds have passed since it stopped |
| Screen | Turns off as usual | Stays on while the proxy is active |
| Battery optimization warning | Shown when needed | Does not exist. A notice about keeping the app open takes its place |
| Buttons at the top | Three icons beside the logo | The same, in the system's toolbar |
| Traffic numbers | "654 MB" | "653.7 MB", in Apple's format |

## Acceptance criteria

1. The switch turns the proxy on and off, and the choice is kept.
2. The proxy stops when the app goes to the background, Wi-Fi is lost or Snowflake is disabled.
3. The screen shows whether the proxy is stopped, starting or running, and today's numbers.
4. Snapshots cover the stopped and running states on iPhone and iPad, in light and dark mode.
5. Automated tests never join the Tor network.
