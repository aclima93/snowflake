# 017: iOS switch in Control Center

**Status:** in development. The owner asked for code before the spec, and still has to confirm decisions 74 to 76

## Purpose

Turn Snowflake on or off without opening the app, like Android's Quick Settings tile.

## Scope

- A switch that people can add to Control Center, the Lock Screen or the Action button. iOS calls these "controls".
- It shows if Snowflake is on, not if the proxy is running. The icon is the same as in the widgets.
- It changes the same setting as the switch in the app, without opening the app's screen.
- The widgets, the switch and the app always agree.

Not in scope: the Shortcuts app, Siri, and macOS, which has a menu bar icon.

## What we found

- iOS starts the app in the background to run the switch's action, even if the app was closed. It freezes the app again
  0.1 to 0.2 seconds after the action ends, as measured in the simulator.
- So the switch can turn Snowflake on, but can't keep the proxy running. The proxy waits for iOS's next background run or
  for someone to open the app. The widgets say which one.
- iOS ignores a closed app's request to update a switch that isn't on the screen. A switch that said "Looking…" would
  still say it after the app closed and the proxy stopped, even after opening Control Center again.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Where | Quick Settings | Control Center, the Lock Screen or the Action button |
| Turning it on | The proxy starts in moments, if the settings allow it | The proxy starts in the next background run, or when the app opens |
| Turning it off | The proxy stops | The same |
| Says what the proxy is doing | Yes | No, only on or off. The widgets do |
| While locked | Works | Allowed, but not tried yet |

## Risks

- People may expect the proxy to start right away, and the switch doesn't say that it hasn't.

## Acceptance criteria

1. The switch works with the app open, in the background and closed, and never opens the app's screen.
2. The setting, the background run and the widgets' copy of the state are all saved before the action ends.
3. Changing the setting in the app also changes the switch.
4. Every text is translated.
