"""Draws the OldSkool app icon: a green ">" prompt and yellow cursor on black.

Usage: python3 Tools/make_app_icon.py "OldSkool Watch App/Assets.xcassets/AppIcon.appiconset/AppIcon.png" preview.png
Needs Pillow and macOS (uses the system SF Mono font). The preview shows the circular watchOS crop.
"""
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SIZE = 1024
GREEN = (48, 209, 88)     # watchOS system green, as used for labels
YELLOW = (255, 214, 10)   # watchOS system yellow, as used for values

def render(out, preview):
    font = ImageFont.truetype("/System/Library/Fonts/SFNSMono.ttf", 560)
    try:
        font.set_variation_by_name("Bold")
    except Exception:
        pass
    glyphs = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(glyphs)
    # Measure ">" and place the cursor block after it, centring the pair
    l, t, r, b = d.textbbox((0, 0), ">", font=font)
    gw, gh = r - l, b - t
    cursor_w, cursor_h, gap = 230, 70, 40
    total = gw + gap + cursor_w
    x0 = (SIZE - total) // 2
    y0 = (SIZE - gh) // 2 - 10
    d.text((x0 - l, y0 - t), ">", font=font, fill=GREEN)
    cy = y0 + gh - cursor_h          # cursor sits on the prompt's baseline
    d.rectangle([x0 + gw + gap, cy, x0 + gw + gap + cursor_w, cy + cursor_h], fill=YELLOW)

    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 255))
    # Soft phosphor glow behind the glyphs
    glow = glyphs.filter(ImageFilter.GaussianBlur(40))
    img = Image.alpha_composite(img, Image.blend(Image.new("RGBA", glow.size, (0,0,0,0)), glow, 0.9))
    img = Image.alpha_composite(img, glyphs)
    img.convert("RGB").save(out)

    # Preview with the circular mask watchOS applies
    mask = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, SIZE - 1, SIZE - 1], fill=255)
    bg = Image.new("RGB", (SIZE, SIZE), (60, 60, 60))
    bg.paste(img.convert("RGB"), (0, 0), mask)
    bg.resize((256, 256), Image.LANCZOS).save(preview)

render(sys.argv[1], sys.argv[2])
