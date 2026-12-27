# 006: View models

**Status:** proposed in part. The owner asked for the code in the same pull request, so merging it approves both.
The home view model waits for question C in [decisions.md](../decisions.md)

## Purpose

Share what each screen shows and how it reacts, so the SwiftUI screens only draw it.

## Scope

- Move `MainViewModel`, `SettingsViewModel` and `StatsViewModel` to `shared`, keeping their packages.
- `StatsViewModel` calculates days, months and years with `kotlinx-datetime`. The results don't change.

Not in scope:

- `HomeViewModel`. It shows the state of `SnowflakeManager`, which depends on who calls IPtProxy.
- Using view models from SwiftUI, which is question M.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| View model class | `androidx.lifecycle`, as today | The same class, from the same library |
| Reading the state | Compose, as today | Swift gets a typed `StateFlow`, but the lists in `StatsViewModel` lose their type |

## Acceptance criteria

1. `MainViewModel` and `SettingsViewModel` move without changes.
2. The states keep their `@Immutable` annotation, so Compose treats them as before.
3. Shared tests cover every settings event, and the days, months and years shown in statistics.
4. The Android snapshots don't change, and the iOS app builds with the view models visible to Swift.
