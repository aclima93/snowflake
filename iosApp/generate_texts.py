"""Writes Sources/Localizable.xcstrings. XcodeGen runs it, see README.md

The texts come from Android's strings.xml files. The ones in Translations exist only on iOS and macOS.
"""

import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent
ANDROID = HERE / "../app/src/main/res"
IOS = HERE / "Translations"
OUTPUT = HERE / "Sources/Localizable.xcstrings"

# Languages with a different name on iOS
LANGUAGES = {"zh-rCN": "zh-Hans"}

# macOS's own versions of Android's texts. In a language without them, Android's translation is better than English
MAC_VERSIONS = [
    "settings_charging_context",
    "settings_unmetered_context",
    "snowflake_waiting_unmetered",
    "snowflake_waiting_charger_unmetered",
    "settings_capacity_warning",
]


def language_of(file):
    qualifier = file.parent.name.removeprefix("values").removeprefix("-")
    return LANGUAGES.get(qualifier, qualifier) or "en"


def unit(element):
    text = re.sub(r"\s+", " ", "".join(element.itertext())).strip()
    text = re.sub(r" ?\\n ?", "\n", text)
    text = re.sub(r"\\(['\"@?])", r"\1", text)
    text = re.sub(r"%(\d+\$)?s", r"%\1@", text)
    text = re.sub(r"%(\d+\$)?d", r"%\1lld", text)
    return {"stringUnit": {"state": "translated", "value": text}}


def localization(element):
    if element.tag != "plurals":
        return unit(element)
    return {"variations": {"plural": {item.get("quantity"): unit(item) for item in element}}}


def read(folder):
    texts = {}
    for file in sorted(folder.glob("values*/strings.xml")):
        for element in ET.parse(file).getroot():
            text = texts.setdefault(element.get("name"), {"extractionState": "manual", "localizations": {}})
            text["localizations"][language_of(file)] = localization(element)
    return texts


def main():
    texts = read(ANDROID) | read(IOS)
    for name in MAC_VERSIONS:
        texts[f"{name}_mac"]["localizations"] = (
            texts[name]["localizations"] | texts[f"{name}_mac"]["localizations"]
        )
    languages = {language for text in texts.values() for language in text["localizations"]}
    for text in texts.values():
        # iOS shows the name of the text when a translation is missing, so English takes its place
        for language in languages:
            text["localizations"].setdefault(language, text["localizations"]["en"])
    catalog = {"sourceLanguage": "en", "strings": texts, "version": "1.0"}
    OUTPUT.write_text(json.dumps(catalog, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")


main()
