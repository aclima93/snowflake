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

# The icons for the menu bar: the whole snowflake while Snowflake is on. While it is off, only its tips, around a ring
# with a pause sign. Lengths are in the units of Android's drawing. macOS picks the color
RADIUS = 5.5
LINE = 1.2
x, y = width / 2, height / 2
snowflake = path.get(NAMESPACE + "pathData")
bars = "".join(
    f'<rect x="{x + side * 1.6 - LINE / 2:g}" y="{y - 2.5:g}" width="{LINE}" height="5" rx="{LINE / 2}"/>'
    for side in (-1, 1)
)
around = f"a{RADIUS},{RADIUS} 0 1,0 {2 * RADIUS:g},0a{RADIUS},{RADIUS} 0 1,0 {-2 * RADIUS:g},0Z"
menu_bar_icons = {
    "MenuBarOn": f'<path d="{snowflake}"/>',
    "MenuBarOff": f"""<clipPath id="tips">
    <path clip-rule="evenodd" d="M0,0H{width:g}V{height:g}H0ZM{x - RADIUS:g},{y:g}{around}"/>
  </clipPath>
  <path clip-path="url(#tips)" d="{snowflake}"/>
  <circle cx="{x:g}" cy="{y:g}" r="{RADIUS}" fill="none" stroke="#000" stroke-width="{LINE}"/>
  {bars}""",
}
info = {"author": "xcode", "version": 1}
for name, drawing in menu_bar_icons.items():
    image = MENU_BAR / f"{name}.imageset"
    image.mkdir(parents=True, exist_ok=True)
    (image / "icon.svg").write_text(
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 {width:g} {height:g}">
  {drawing}
</svg>
"""
    )
    contents = {
        "images": [{"filename": "icon.svg", "idiom": "universal"}],
        "info": info,
        "properties": {"preserves-vector-representation": True, "template-rendering-intent": "template"},
    }
    (image / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
(MENU_BAR / "Contents.json").write_text(json.dumps({"info": info}, indent=2) + "\n")
