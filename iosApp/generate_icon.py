# Writes Sources/AppIcon.icon and the icon for the Mac's menu bar from Android's launcher icon, so all apps always
# have the same one. XcodeGen runs it
import json
import math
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

# The icons for the menu bar: the whole snowflake while Snowflake is on, and with a slash across it while it is off.
# Lengths are in the units of Android's drawing. macOS picks the color
SLASH = 1.5
GAP = 2.6
REACH = 7.6
CURVE_STEPS = 8
x, y = width / 2, height / 2


def outline(data):
    """The points around the drawing. Android's has a single outline, made of lines and curves"""
    points = [(0, 0)]
    for command, numbers in re.findall(r"([A-Z])([^A-Z]*)", data):
        values = [float(number) for number in re.findall(r"-?[\d.]+", numbers)]
        last = points[-1]
        match command:
            case "M":
                points = [tuple(values)]
            case "L":
                points.append(tuple(values))
            case "H":
                points.append((values[0], last[1]))
            case "V":
                points.append((last[0], values[0]))
            case "C":
                corners = [last, *zip(values[::2], values[1::2])]
                for step in range(1, CURVE_STEPS + 1):
                    end = step / CURVE_STEPS
                    shares = ((1 - end) ** 3, 3 * end * (1 - end) ** 2, 3 * end**2 * (1 - end), end**3)
                    points.append(tuple(sum(s * c[axis] for s, c in zip(shares, corners)) for axis in (0, 1)))
            case "Z":
                pass
            case _:
                raise ValueError(f"Android's icon has a new kind of line: {command}")
    return points


def beside_slash(points, side):
    """The part of the drawing on one side of the slash, after the gap"""
    distances = [side * ((px - x) - (py - y)) / 2**0.5 - SLASH / 2 - GAP for px, py in points]
    kept = []
    for i, (point, distance) in enumerate(zip(points, distances)):
        if (distance > 0) != (distances[i - 1] > 0):
            share = distance / (distance - distances[i - 1])
            kept.append(tuple(here + share * (before - here) for here, before in zip(point, points[i - 1])))
        if distance > 0:
            kept.append(point)
    return kept


def slash():
    """A line from the top left to the bottom right, with round ends"""
    ends = [(-REACH, math.pi * 3 / 4), (REACH, math.pi * 7 / 4)]
    return [
        (x + end + SLASH / 2 * math.cos(angle), y + end + SLASH / 2 * math.sin(angle))
        for end, start in ends
        for angle in (start + math.pi * step / CURVE_STEPS for step in range(CURVE_STEPS + 1))
    ]


def drawn(*shapes):
    return "".join("M" + "L".join(f"{px:.3f},{py:.3f}" for px, py in shape) + "Z" for shape in shapes)


snowflake = outline(path.get(NAMESPACE + "pathData"))
menu_bar_icons = {
    "MenuBarOn": drawn(snowflake),
    "MenuBarOff": drawn(beside_slash(snowflake, 1), beside_slash(snowflake, -1), slash()),
}
info = {"author": "xcode", "version": 1}
for name, drawing in menu_bar_icons.items():
    image = MENU_BAR / f"{name}.imageset"
    image.mkdir(parents=True, exist_ok=True)
    (image / "icon.svg").write_text(
        f"""<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 {width:g} {height:g}">
  <path d="{drawing}"/>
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
