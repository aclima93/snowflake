# 003: Preferences and STUN servers

**Status:** proposed. The owner asked for the code in the same pull request, so merging it approves both

## Purpose

Share how settings are saved, and how the list of STUN servers is fetched, saved and chosen.

## Scope

- Move `AppDataStore`, `FetchStunServers`, `RefreshStunServers` and `GetSnowflakeConfig` to `shared`,
  keeping their packages.
- Replace direct calls to Timber, which is Android only, with two small functions in `shared`. Android
  still logs through Timber, with the same tags and messages. Apple platforms use `NSLog`.
- Hide the classes that use DataStore or Ktor types from Swift.

Not in scope: using them from the iOS app. That needs answers to questions J and L in
[decisions.md](../decisions.md).

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Preferences | DataStore, same file and keys as today | DataStore works, but where to save the file is open |
| HTTP | Ktor with CIO, as today | CIO can't use HTTPS there. The Darwin engine works, but nothing uses it yet |
| Logs | Timber, only in debug builds | `NSLog`, in every build until question J is answered |

## Acceptance criteria

1. Android reads the preferences it saved before this change. Keys, defaults and file name don't change.
2. `AppDataStore` and `GetSnowflakeConfig` move without changes to their logic.
3. Shared tests cover defaults, saving and clearing every preference, choosing a server, refreshing only
   after two days, and unusable responses. They pass on the JVM, macOS and the iOS simulator.
4. The iOS app builds through Swift export with this code in `shared`.
