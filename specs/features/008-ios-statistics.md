# 008: iOS statistics screen

**Status:** decided. This is the second part of feature 8, after
[settings](008-ios-settings.md)

## Purpose

Let people see how much they have helped over time, as on Android.

## Scope

- The same table as on Android: connections, received and sent, for each of the last 5 days, then the months and
  years when there is more than one, then the total. The order, texts and colors are the same.
- A button on the home screen opens it, to the left of the settings button, as on Android. It opens as a sheet with a
  close button, like settings (decision 38).
- The table updates while it is open.
- `StatsViewModel` in `shared` already chooses and adds up the rows, so no shared rule changes. Swift export loses the
  type of its lists, so `shared` gives Swift plain lists instead, only in the code for Apple platforms.

- Every text in the iOS app becomes a key in `Localizable.xcstrings` (decision 44).

Not in scope: the about screen, translations (feature 9), charts, and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Text that doesn't fit its column | Slides sideways. "Connections" doesn't fit on a Pixel 9 | Each column is as wide as its content. Text gets smaller only when the chosen size is too large to fit (decision 42), and very large text becomes a list (decision 53) |
| Traffic numbers | "654 MB" | "653.7 MB", in Apple's format, as on the home screen |
| Dates | In the phone's language, such as "Jan 15" | Same, written by Apple's own formatter |
| Screen readers | TalkBack reads each cell on its own | VoiceOver reads one row at a time and names each number (decision 43) |
| Data | Kept in the Google account's backup | Kept in iCloud or computer backups (decision 51) |

## Acceptance criteria

1. The table shows the same rows as Android for the same data, including days without any activity.
2. With no data yet, it shows today and the total, both with zeros.
3. New connections and traffic appear while the screen is open.
4. No text is cut off on an iPhone at the default text size.
5. Snapshots cover the screen with days, months, years and a total on iPhone and iPad, in light and dark mode, plus the
   home screen's new button.
6. Automated tests never join the Tor network.
