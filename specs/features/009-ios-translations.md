# 009: iOS translations

**Status:** waiting for the owner's decisions

## Purpose

Show the iOS app in the same languages as the Android app, without anyone translating the same text twice.

## Today

- Android has 10 translations. Volunteers make them on
  [Weblate](https://hosted.weblate.org/projects/snowflake-volunteers/), and they are saved in `app/src/main/res/values-*/strings.xml`.
- iOS uses 50 texts. 39 are Android's, under the same names (decision 44). One, `app_name`, is never translated. The
  other 10 exist only on iOS.
- Portuguese covers all 39. Czech, German, French, Japanese, Romanian, Turkish, Vietnamese and Simplified Chinese miss
  only `snowflake_starting`. Persian has 8.
- iOS can't read Android's files. It needs a `Localizable.xcstrings`.

## Scope

- Android's files stay the only place for the texts that both apps share, English included.
- A small script turns them into `Localizable.xcstrings`. It converts plurals, placeholders and escaped characters, and
  uses English where a translation is missing. Without that, iOS shows the name of the key.
- The texts that only iOS has go in `iosApp/Translations`, in Android's format, so Weblate can translate them too. A
  text there replaces Android's text with the same name. Two need that: `settings_background_context`, which says "iOS"
  instead of "Android", and `about_text4`, which names Onion Browser (decision 45).
- The Swift code does not change, because the names of the texts stay the same.

A trial of the script already works: the app builds with all 10 languages, no English text changed, and the home screen
appears correctly in Portuguese, German and Japanese, and in Persian with English where a translation is missing.

Not in scope: new languages, better translations of existing texts, the App Store page, and any change to Android.

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Format | `strings.xml`, one per language | `Localizable.xcstrings`, one for all languages |
| Missing translation | Shows English on its own | Shows the name of the key, so the script fills in English |
| Portuguese | One translation, `pt`, for Portugal and Brazil | Same |
| Persian | The layout goes from right to left | Same, without extra code |

## Open questions

1. **Is the generated file committed?** Recommended: no. XcodeGen runs the script, and CI and developers already run
   XcodeGen before building. If it were committed, every change from Weblate would fail CI until someone ran the script.
   The cost is that new texts go in a `strings.xml`, and not in Xcode's own editor.
2. **Who translates the texts that only iOS has?** Recommended: the Portuguese ones are written now and reviewed by the
   owner. The other languages show English until volunteers translate them, which needs Bloco to add the new files to
   Weblate. The two texts that replace Android's reuse its translations, with only the names changed.
3. **Is Persian included?** Recommended: yes, as on Android, even though most of the app is in English for now.

## Acceptance criteria

1. The app follows the language of the device, or the one chosen for it in the Settings app of iOS.
2. A device in European or Brazilian Portuguese shows Portuguese.
3. No language ever shows the name of a key.
4. Plurals follow each language's rules, such as "few" and "many" in Czech.
5. A new translation in Android's files reaches iOS without any other change.
6. Tests check that every language has every text, with the same placeholders as in English.
7. The English snapshots do not change.
