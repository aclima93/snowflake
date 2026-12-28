# 008: iOS statistics screen

**Status:** waiting for the owner's decisions. This is the second part of feature 8, after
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

Not in scope: the about screen, translations (feature 9), charts, and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Text that doesn't fit its column | Slides sideways. "Connections" doesn't fit on a Pixel 9 | To be decided, question 1. SwiftUI has no sliding text |
| Traffic numbers | "654 MB" | "653.7 MB", in Apple's format, as on the home screen |
| Dates | In the phone's language, such as "Jan 15" | Same, written by Apple's own formatter |
| Screen readers | TalkBack reads each cell on its own | To be decided, question 2 |
| Data | Kept in the Google account's backup | Only on the device (decision 26) |

## Open questions

1. **What happens to text that doesn't fit?** Recommended: make each column as wide as its content needs, so
   "Connections" fits at the usual text sizes. With very large text, the table shrinks its text until it fits. The
   alternative is to build Android's sliding text by hand, which is harder to read.
2. **How does VoiceOver read the table?** Recommended: one row at a time, with the column names, such as "Today, 12
   connections, 1.2 MB received, 653.7 MB sent". The alternative is one cell at a time, as on Android, where a number
   is read without saying what it counts.

## Acceptance criteria

1. The table shows the same rows as Android for the same data, including days without any activity.
2. With no data yet, it shows today and the total, both with zeros.
3. New connections and traffic appear while the screen is open.
4. No text is cut off on an iPhone at the default text size.
5. Snapshots cover the screen with days, months, years and a total on iPhone and iPad, in light and dark mode, plus the
   home screen's new button.
6. Automated tests never join the Tor network.
