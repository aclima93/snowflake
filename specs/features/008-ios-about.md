# 008: iOS about screen

**Status:** decided. This is the last part of feature 8, after
[settings](008-ios-settings.md) and [statistics](008-ios-statistics.md)

## Purpose

Explain what Snowflake is, how it works and whether it is safe, as on Android.

## Scope

- The app's version, centered below the title and before the questions. Android's screen doesn't have it.
- The same five questions and answers as on Android, in the same order, on a screen that scrolls.
- A button on the home screen opens it, to the left of the statistics button, as on Android. It opens as a sheet with a
  close button, like the other two screens (decision 38).
- Tapping the large text on the home screen, "Enable Snowflake…" or "Snowflake is Active…", opens it too, as on
  Android.
- The address in the second answer is a link, and it opens in the browser.
- Every text is a key in `Localizable.xcstrings`, with Android's name (decision 44).

Not in scope: translations (feature 9), new questions, and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Apps for people who are censored | "Tor Browser or Orbot" | "Onion Browser or Orbot", because [there is no Tor Browser for iOS](https://support.torproject.org/tormobile/tormobile-3/) (decision 45) |
| App version | Only in the system settings | At the top of the screen, also on macOS (decision 92) |
| Who made the app | "Bloco, an Android studio based in Portugal" | Same text (decision 46) |
| Copying text | Any part of a title or an answer | A whole title or answer at a time. SwiftUI can't select part of a text on iOS |
| Titles in screen readers | Read as plain text | Marked as headings, so VoiceOver can jump between questions |

## Acceptance criteria

1. The screen shows the app's version and then the five questions and answers with Android's texts, except for the apps in the fourth answer.
2. Both the button and the large text on the home screen open it.
3. The link opens `https://snowflake.torproject.org`.
4. Nothing is cut off at the largest text size.
5. Snapshots cover the screen on iPhone and iPad, in light and dark mode, plus the home screen's new button.
6. Automated tests never join the Tor network.
