"""Rasterize the supplied Cue SVG into platform icon sizes."""
import json
from pathlib import Path

import resvg_py

root = Path(__file__).resolve().parents[1]
source = root / "desgine" / "cue-app-icon.svg"
svg_string = source.read_text(encoding="utf-8")


def render(path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(resvg_py.svg_to_bytes(svg_string=svg_string,
                                           width=size, height=size))


render(root / "assets" / "icon.png", 1024)
for density, size in {
    "mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192,
}.items():
    render(root / "android" / "app" / "src" / "main" / "res" /
           f"mipmap-{density}" / "ic_launcher.png", size)

ios_dir = root / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
contents = json.loads((ios_dir / "Contents.json").read_text(encoding="utf-8"))
for icon in contents["images"]:
    if "filename" not in icon:
        continue
    points = float(icon["size"].split("x")[0])
    scale = int(icon["scale"].rstrip("x"))
    render(ios_dir / icon["filename"], round(points * scale))

web = root / "web"
render(web / "favicon.png", 32)
for name, size in {
    "Icon-192.png": 192, "Icon-512.png": 512,
    "Icon-maskable-192.png": 192, "Icon-maskable-512.png": 512,
}.items():
    render(web / "icons" / name, size)
print("Rendered Cue icons for Android, iOS, and web.")
