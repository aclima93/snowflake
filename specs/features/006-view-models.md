# 006: View models

**Status:** approved. All view models are shared. SwiftUI will use them as decision 27 in
[decisions.md](../decisions.md) says, from feature 7

## Purpose

Share what each screen shows and how it reacts, so the SwiftUI screens only draw it.

## Scope

- Move `MainViewModel`, `SettingsViewModel` and `StatsViewModel` to `shared`, keeping their packages.
  `HomeViewModel` follows in [proxy control](005-proxy-control.md).
- `StatsViewModel` calculates days, months and years with `kotlinx-datetime`. The results don't change.

Not in scope: using view models from SwiftUI, which starts with feature 7.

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
