# 008: iOS settings screen

**Status:** in development. The owner settled its decisions (38 to 41). Settings is the first part of feature 8. The statistics and about
screens get their own specs

## Purpose

Let people choose when the proxy runs and how many people it helps, as on Android.

## Scope

- A settings screen with the parts and order of the Android one, built with Apple's own controls (decision 28):
  switches for "Run in the background", "Unmetered network only" and "Charging only", and a slider for how many people to help
  at the same time, from 1 to 5 or unlimited.
- A button on the home screen opens it (decision 31).
- Every change is saved at once, with the same default values as Android.
- The home screen's notice follows the settings.
- `SettingsViewModel` in `shared` already does all of this work, so no shared rule changes. `Dependencies` for
  Apple platforms only gains a way to close it, which Android does by itself when the user leaves the screen.

Not in scope: statistics and about screens, translations (feature 9), and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Changing when the proxy runs | The current work keeps its old rules until it ends or Snowflake is turned off, because `ConfigureWorkers` uses `KEEP`. Found by reading the code, not tested | Applies at once, and can stop or start the proxy |
| Changing how many people to help | Applies the next time the proxy starts | Same. It happens more often, because leaving the app stops the proxy |
| What counts as "unmetered" | The system decides for each network | Wi-Fi and cable, except personal hotspots and Low Data Mode (decision 33) |
| "Charging only" on a full battery that is still plugged in | The system decides | Counts as charging |
| The system can block background runs | Battery optimization, with a warning on the home screen | "Background App Refresh" in the Settings app |

## Decisions

The owner settled these before the code. They are also in [decisions.md](../decisions.md).

- **38:** the screen opens as a sheet over the home screen, with a close button.
- **39:** the texts are the same as on Android. Only "We'll ask Android to start the app in the background" names
  iOS instead.
- **40:** the home screen's notice follows the settings:
  - The first sentence adds only the conditions that are on: "Keep this app open to help the most.", with
    "on Wi-Fi", "while charging" or "on Wi-Fi while charging" after "open".
  - The second is "When it is closed, iOS decides when Snowflake can run." With "Run in the background" off, it is
    "It stops when you close the app."
- **41:** when "Background App Refresh" is off for the app, a warning below the first switch says so, with a button
  that opens the app's page in Settings. What iOS reports in Low Power Mode has to be checked on a real device.

While Snowflake is on but its rules keep the proxy stopped, the home screen still says "Snowflake is Active. You're
helping bypass censorship." [Feature 20](020-waiting-text.md) changes it on every platform.

## Acceptance criteria

1. Each setting is saved, and is still there after the app is closed and opened again.
2. Turning on "Charging only" on battery, or "Unmetered network only" on cellular data, stops a running proxy. Turning it off
   starts it again.
3. After a change to how many people to help, the screen says when it applies.
4. The home screen's notice never mentions a condition that is off.
5. VoiceOver reads the slider's value as text, such as "Help 2 persons at the same time".
6. Snapshots cover the settings screen on iPhone and iPad, in light and dark mode, plus the home screen's new button.
7. Automated tests never join the Tor network.
