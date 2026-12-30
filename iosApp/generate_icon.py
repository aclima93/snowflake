# Writes Sources/AppIcon.icon and the icon for the Mac's menu bar from Android's launcher icon, so all apps always
# have the same one. XcodeGen runs it
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).parent
ANDROID = HERE / "../app/src/main/res"
ICON = HERE / "Sources/AppIcon.icon"
MENU_BAR = HERE / "Sources/Mac/MenuBar.xcassets"
NAMESPACE = "{http://schemas.android.com/apk/res/android}"
SIZE = 1024

# Android has no dark icon. This is the main color of both apps in dark mode, on black as their background
DARK_COLOR = "#81D3DE"
DARK_BACKGROUND = "#000000"

# iOS mixes this one with the tint that the person chose
TINTED_COLOR = "#FFFFFF"


def solid(color):
    red, green, blue = (int(color[i : i + 2], 16) / 255 for i in (1, 3, 5))
    return {"solid": f"srgb:{red:.5f},{green:.5f},{blue:.5f},1.00000"}


def per_appearance(light, **others):
    return [{"value": solid(light)}, *({"appearance": name, "value": solid(color)} for name, color in others.items())]


launcher = (ANDROID / "mipmap-anydpi/ic_launcher.xml").read_text()
inset = float(re.search(r'android:inset="([\d.]+)%"', launcher)[1]) / 100
colors = ET.parse(ANDROID / "values/colors.xml").getroot()
background = colors.find("color[@name='ic_launcher_background']").text
vector = ET.parse(ANDROID / "drawable/ic_launcher_foreground.xml").getroot()
width, height = (float(vector.get(f"{NAMESPACE}viewport{side}")) for side in ("Width", "Height"))
[path] = vector.findall("path")

# Android draws on 108 dp and shows only the 72 dp in the middle
drawing = SIZE * (1 - 2 * inset) * 108 / 72
margin = (SIZE - drawing) / 2
svg = f"""<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" viewBox="0 0 {SIZE} {SIZE}">
  <path transform="translate({margin:.3f} {margin:.3f}) scale({drawing / width:.5f} {drawing / height:.5f})"
    d="{path.get(NAMESPACE + 'pathData')}"/>
</svg>
"""
icon = {
    "fill-specializations": per_appearance(background, dark=DARK_BACKGROUND),
    "groups": [
        {
            "layers": [
                {
                    "fill-specializations": per_appearance(
                        path.get(f"{NAMESPACE}fillColor"), dark=DARK_COLOR, tinted=TINTED_COLOR
                    ),
                    "glass": False,
                    "image-name": "snowflake.svg",
                    "name": "snowflake",
                }
            ],
            "shadow": {"kind": "none", "opacity": 0.5},
            "translucency": {"enabled": False, "value": 0.5},
        }
    ],
    "supported-platforms": {"squares": ["iOS", "macOS"]},
}
(ICON / "Assets").mkdir(parents=True, exist_ok=True)
(ICON / "Assets/snowflake.svg").write_text(svg)
(ICON / "icon.json").write_text(json.dumps(icon, indent=2) + "\n")

# Only the snowflake, without margins. macOS picks its color
image = MENU_BAR / "MenuBarIcon.imageset"
image.mkdir(parents=True, exist_ok=True)
(image / "snowflake.svg").write_text(
    f"""<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 {width:g} {height:g}">
  <path d="{path.get(NAMESPACE + 'pathData')}"/>
</svg>
"""
)
contents = {
    "images": [{"filename": "snowflake.svg", "idiom": "universal"}],
    "info": {"author": "xcode", "version": 1},
    "properties": {"preserves-vector-representation": True, "template-rendering-intent": "template"},
}
(image / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
(MENU_BAR / "Contents.json").write_text(json.dumps({"info": contents["info"]}, indent=2) + "\n")
