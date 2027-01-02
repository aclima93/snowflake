# 014: Accessibility

**Status:** done

## Purpose

Let people who use very large text or a screen reader use every part of both apps.

## What we found

We ran Apple's accessibility audit on every iOS screen, in light and dark mode and with the largest text. On Android we
only read the code. The contrast of every text is above the recommended minimum on both.

| | Problem | Platform | Fix |
|---|---|---|---|
| 1 | The three buttons at the top overlap with very large text | iOS | The system's toolbar limits their size, and the logo gets smaller so that all three fit. Holding one shows it large, with its name |
| 2 | Words break in the middle in the home screen's boxes with very large text | iOS | One box per row |
| 3 | The statistics table shrinks to small text, even for someone who chose the largest | iOS | A list instead of the table |
| 4 | TalkBack should read switches as "selected" and not as on or off | Android | Mark them as switches |
| 5 | The slider for how many people to help has no name and is read as a percentage | Android | Read its name and value, as on iOS |
| 6 | The home screen doesn't scroll, so large text can be cut | Android | Let it scroll |
| 7 | The about screen's titles are not marked as headings | Android | Mark them, as on iOS |
| 8 | Screen readers call the main switch "Disabled", without saying what is disabled | Both | They say "Snowflake". The visible text stays |
| 9 | Screen readers say nothing when the proxy starts or stops | Both | Announce it |
| 10 | Nothing says that the home screen's large text opens the about screen | Both | Screen readers say what a tap does |
| 11 | Words also break next to switches with very large text, in settings and in some languages on the home screen | iOS | None. The switch stays next to its text, as on Android |

## Android vs iOS

| | Android | iOS and iPadOS |
|---|---|---|
| Very large text | Up to 200%, chosen by the person | Up to about 300%, in five extra sizes. Fixes 1, 2 and 3 apply only to those |
| Text that doesn't fit | Slides sideways | Goes to the next line, or the layout changes |
| When the proxy starts, screen readers say | "Snowflake is Active. You’re helping bypass censorship." | "Snowflake: Looking for someone to help…" |
| How it is announced | An invisible element at the end of every screen, which TalkBack reads when its text changes. TalkBack can also stop on it, so its text must stay true while the proxy runs | A direct announcement. Android's equivalent is deprecated, and TalkBack may ignore it |

## Acceptance criteria

1. With the largest text on iOS, no buttons overlap on the home screen, and no words break in its boxes, in
   English, Portuguese and German. Switches stay next to their text, even when a word breaks.
2. With very large text, iOS statistics keep the chosen size. They stay a table only when it fits.
3. With normal text sizes, no iOS screen changes.
4. VoiceOver reads the main switch as "Snowflake", on or off. Voice Control accepts that name and the visible text.
5. VoiceOver says when the proxy starts and stops, but not each time someone connects.
6. VoiceOver says what the home screen's large text opens.
7. TalkBack does the same on Android, and fixes 4 to 7 are in place.
8. With normal text sizes, no Android screen changes. With the largest text, the whole home screen can be reached by
   scrolling.
