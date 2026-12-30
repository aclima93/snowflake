# 013: iOS app icon

**Status:** in development. The owner approved the images

## Purpose

Give the iOS app the same icon as the Android app.

## Scope

- `iosApp/generate_icon.py` reads Android's own files and writes `Sources/AppIcon.icon`, the format of Apple's Icon
  Composer. It takes the drawing, its size and both colors, so a new Android icon reaches iOS without other changes.
- XcodeGen runs it, and the result is not committed, like the texts (decision 47).
- Android has no dark icon, so the script has the colors for iOS's dark and tinted versions.
- Xcode makes the images for iOS 18 from the same file.

Not in scope: the "Plants" icon of the panic button, and the image for the App Store page.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Format | Vector drawable | SVG inside an Icon Composer file, generated |
| Shape | The phone decides, often a circle | Rounded square |
| Dark mode | Same icon | Light blue on black, the app's own dark colors, if the person chose dark icons |
| Tinted | From one shape, with the phone's colors | A white snowflake, tinted by iOS |
| Edges | Flat | iOS 26 adds a thin glass edge to every icon. The snowflake itself stays flat |

## Acceptance criteria

1. The light icon has the same drawing, colors and proportions as Android's on its home screen.
2. It appears on the home screen on iOS 18 and 26.
3. The snowflake is easy to see in the light, dark and tinted versions.
4. No copy of Android's drawing is committed.
