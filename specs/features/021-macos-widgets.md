# 021: macOS widgets

**Status:** waiting for the owner's decisions. No code yet

## Purpose

Show on the Mac's desktop and in Notification Center whether Snowflake is running and what it did today, as the
[iOS widgets](016-ios-widgets.md) do. Turn it on or off from there.

## Scope

- The same two widgets as on iOS, with and without a switch, in small and medium. They look the same and use the same
  code.
- They show what the app saved last, as on iOS (decision 89), and have no Kotlin code.
- From macOS 26, the iOS switch for Control Center too. Older versions of macOS don't have switches made by apps.
- Turning Snowflake on with a switch doesn't open the window. If the app is closed, it opens as it does at login, with
  only its menu bar icon.
- Clicking anywhere else on a widget opens the window.

Not in scope: the large sizes, and the round and rectangular ones, which don't exist on macOS.

## What we found

We tried a tiny app with one widget, which is not in the repository, on macOS 27.3.

| How the app is signed | Can it share data with its widget? |
|---|---|
| Without an Apple account, as our `.dmg` is today | No. macOS refuses: "Requestor's signature does not allow it to access a TCC-protected group container" |
| With an Apple account, and a shared folder whose name starts with the account's team | Yes, and without asking the person |

- So widgets need the Mac app to be signed with an Apple account. The release needs the same, so that macOS opens the
  app without a warning ([015](015-macos-release.md)).
- Xcode also refuses to build the app without an account if the shared folder has the same name as on iOS. With a name
  that has no team it builds, but the trial app didn't finish opening.
- After the trial app changed from no account to an account, macOS asked the person before letting it open its own data.
  Snowflake would do the same to people who update from a version without an account.
- The iOS switch uses `LiveActivityIntent`, so that iOS runs its action in the app. macOS doesn't have it.

Not tried: adding a widget to the desktop, whether the widget opens the shared folder too, where macOS runs the action
of a switch, and how much memory a widget can use.

## Android vs iOS vs macOS

| | Android | iOS and iPadOS | macOS, with this feature |
|---|---|---|---|
| Widgets | None | Home Screen and Lock Screen | Desktop and Notification Center |
| Switch outside the app | Quick Settings tile | Widget and Control Center | Widget and menu bar icon. Control Center from macOS 26 |
| Turning it on opens the app's screen | No | Yes, because the proxy only runs for long with the app open | No, because the app keeps running without a window |
| Up to date | The notification, at once | At once while the app is open | While the app runs, which is whenever the proxy does |

The menu bar icon already shows the state and turns Snowflake on and off. The widgets add today's numbers, and a place
that stays visible when macOS hides menu bar icons.

## Decisions for the owner

| | Question | Recommendation | Instead |
|---|---|---|---|
| 1 | When to write the code? | After the Mac app is signed with Bloco's Apple account | Now, tested only on a Mac with an account. Nobody could use it until then |
| 2 | Which widgets? | The same two as on iOS, in small and medium | Only the one with a switch |
| 3 | Does turning it on open the window? | No, as on Android | Yes, as on iOS |
| 4 | Add the switch to Control Center, from macOS 26? | Yes. The code is almost the same as on iOS | No, because the menu bar icon is there already |
| 5 | What happens when someone builds the app without an account? | The app has no widgets, and everything else works | An account becomes necessary to build it |

## Risks

- Everything waits for an Apple account that we don't have yet.
- macOS can limit how often an app without a window updates its widgets. The number of connections could be some minutes
  old.
- macOS can draw desktop widgets without color while another window is in use. The widget has to be clear without it.
- If the app crashes while the proxy runs, the widget says that it is running until the app opens again, as on iOS.
- An iPhone's widgets can also show up on its owner's Mac. Those show what the iPhone is doing, not the Mac.

## Acceptance criteria

1. The widgets show the right state after turning Snowflake on or off in the window, the menu bar icon or the menus.
2. After the app quits, they don't say that it is running.
3. The switches work with the window open, with it closed and with the app closed. They never open the window.
4. Only one copy of the app is open after using a switch.
5. The app and its widgets share data without macOS asking the person anything.
6. Without an Apple account, the project still builds and passes its tests.
7. No iOS or Android snapshot changes. The macOS widgets have snapshots, approved by the owner.
