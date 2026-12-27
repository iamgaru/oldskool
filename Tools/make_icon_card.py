"""Draws icon.png for the README: the round app icon on black, with its name,
the same size as the oldskool.png screenshot (416 x 496).

Usage: python3 Tools/make_icon_card.py "OldSkool Watch App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" icon.png
Needs Pillow and macOS (uses the system SF font).
"""
import sys
from PIL import Image, ImageDraw, ImageFont

W, H, D = 416, 496, 280   # card size and icon diameter
S = 4                     # drawn 4x larger, then scaled down for smooth edges


def render(src, out):
    card = Image.new("RGB", (W * S, H * S), "black")
    icon = Image.open(src).convert("RGB").resize((D * S, D * S), Image.LANCZOS)
    mask = Image.new("L", (D * S, D * S), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, D * S - 1, D * S - 1], fill=255)
    x, y = (W - D) // 2 * S, 80 * S
    card.paste(icon, (x, y), mask)
    d = ImageDraw.Draw(card)
    # A faint rim, so the black icon shows against the black card
    d.ellipse([x, y, x + D * S - 1, y + D * S - 1], outline=(58, 58, 60), width=3 * S)
    font = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", 34 * S)
    l, t, r, b = d.textbbox((0, 0), "OldSkool", font=font)
    d.text(((W * S - (r - l)) // 2 - l, y + D * S + 34 * S - t), "OldSkool", font=font, fill=(235, 235, 235))
    card.resize((W, H), Image.LANCZOS).save(out)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    render(sys.argv[1], sys.argv[2])
