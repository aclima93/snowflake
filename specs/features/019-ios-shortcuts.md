# 019: Snowflake in the Shortcuts app

**Status:** in development. The owner settled its decisions (76, 80, 81 and 83) and still has to confirm 82

## Purpose

Let people turn Snowflake on or off automatically, for example when the device starts charging.

## Scope

- One action in the Shortcuts app, "Turn Snowflake on or off". It does the same as the switches in the widgets and in
  Control Center: turning Snowflake on also opens the app, and turning it off doesn't.
- The action starts out set to on, because that is what most automations are for.
- A short section at the end of the settings, on iOS only. It says which action to add and has a button that opens the
  Shortcuts app where people choose when the automation runs.

Not in scope: Siri phrases, ready-made shortcuts and macOS.

## What we found

- An app can't create an automation, or suggest one for people to accept. Apple only lets apps offer actions, so people
  have to choose when it runs and add the action themselves.
- `shortcuts://create-automation` opens the list of triggers directly. Apple only documents addresses for
  [opening the app, and for creating and running shortcuts](https://support.apple.com/guide/shortcuts/apd624386f42/ios),
  so a later version of iOS could stop supporting it. With an address it doesn't know, the Shortcuts app still opens,
  on its list of shortcuts (tried on iOS 18.6 and 26.5).
- iOS adds an "Open When Run" switch to the action by itself. People who don't want to see the app can turn it off. The
  proxy then waits for iOS's next background run.

## Android vs iOS

Android has nothing like this. Its app can stay in the background and follow the charger by itself.

On iOS, "Charging only" also follows the charger, but only while the app is open or iOS runs it in the background. An
automation can open the app at the right moment.

## Risks

- iOS may ask to unlock the device before it opens the app, so an automation may wait for that. This can only be tried
  on a real device.
- If Apple changes the address, the button only opens the Shortcuts app. People then have to open its Automation tab
  themselves.

## Checked by hand

In the simulator, with a fake proxy: the button opened the list of triggers and the action turned Snowflake on with the
app closed, on iOS 18.6 and 26.5. Turning it off, and the switch in Control Center, were checked only on 26.5. An
automation that runs by itself has not been tried.

## Acceptance criteria

1. The action appears once in the Shortcuts app and can turn Snowflake on or off, with the app open or closed.
2. The button opens the Shortcuts app on the oldest and newest iOS versions that we test.
3. The section doesn't appear on macOS.
4. Every text can be translated.
