"""Generates original app artwork: launcher icon, adaptive foreground, splash logo and
an iOS-friendly short chime. Run: python tool/make_assets.py  (needs Pillow)."""
import math, struct, wave
from pathlib import Path
from PIL import Image, ImageDraw

EMERALD, CREAM, GOLD = (20, 92, 70), (247, 244, 235), (198, 166, 106)
OUT = Path(__file__).resolve().parent.parent / "assets" / "branding"
OUT.mkdir(parents=True, exist_ok=True)
S = 1024 * 4  # supersample, downscale at the end for smooth edges


def mosque(d: ImageDraw.ImageDraw, cx, base, w, color, gold):
    """Minimal mosque silhouette: central dome, two side domes, two minarets."""
    u = w / 10
    # main hall + base
    d.rectangle([cx - 4.2 * u, base - 1.1 * u, cx + 4.2 * u, base], fill=color)
    d.rectangle([cx - 2.6 * u, base - 3.0 * u, cx + 2.6 * u, base], fill=color)
    # main dome (onion-ish: ellipse + pointed tip)
    d.ellipse([cx - 2.2 * u, base - 5.4 * u, cx + 2.2 * u, base - 2.2 * u], fill=color)
    d.polygon([(cx - 0.9 * u, base - 5.0 * u), (cx + 0.9 * u, base - 5.0 * u), (cx, base - 6.1 * u)], fill=color)
    # side domes
    for sx in (-1, 1):
        x = cx + sx * 3.3 * u
        d.rectangle([x - 0.9 * u, base - 1.9 * u, x + 0.9 * u, base], fill=color)
        d.ellipse([x - 0.9 * u, base - 2.7 * u, x + 0.9 * u, base - 1.1 * u], fill=color)
        d.polygon([(x - 0.35 * u, base - 2.55 * u), (x + 0.35 * u, base - 2.55 * u), (x, base - 3.1 * u)], fill=color)
    # minarets
    for sx in (-1, 1):
        x = cx + sx * 4.6 * u
        d.rectangle([x - 0.32 * u, base - 6.6 * u, x + 0.32 * u, base], fill=color)
        d.rectangle([x - 0.5 * u, base - 5.0 * u, x + 0.5 * u, base - 4.75 * u], fill=color)
        d.polygon([(x - 0.32 * u, base - 6.6 * u), (x + 0.32 * u, base - 6.6 * u), (x, base - 7.6 * u)], fill=color)
    # gold crescent above main dome
    r = 0.42 * u
    cy = base - 6.75 * u
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=gold)
    d.ellipse([cx - r + 0.22 * u, cy - r - 0.08 * u, cx + r + 0.22 * u, cy + r - 0.08 * u], fill=(0, 0, 0, 0))


def arch_with_mosque(img, box):
    """Cream arch (rounded top) containing the emerald mosque."""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(img)
    w = x1 - x0
    d.ellipse([x0, y0, x1, y0 + w], fill=CREAM)
    d.rectangle([x0, y0 + w / 2, x1, y1], fill=CREAM)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    mosque(ImageDraw.Draw(layer), (x0 + x1) / 2, y1 - w * 0.2, w * 0.78, EMERALD, GOLD)
    img.alpha_composite(layer)


def save(img, name, size):
    img.resize((size, size), Image.LANCZOS).save(OUT / name)


# 1) full launcher icon (iOS + legacy Android): emerald rounded square + arch
icon = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ImageDraw.Draw(icon).rounded_rectangle([0, 0, S, S], radius=S * 0.0, fill=EMERALD)  # OS masks corners
arch_with_mosque(icon, (S * 0.2, S * 0.17, S * 0.8, S * 0.82))
save(icon.convert("RGB"), "icon.png", 1024)

# 2) adaptive foreground (transparent, content inside 66% safe zone)
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
arch_with_mosque(fg, (S * 0.3, S * 0.26, S * 0.7, S * 0.74))
save(fg, "icon_foreground.png", 1024)

# 3) splash logo: arch + mosque on transparent (shown on cream / dark bg)
sp = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(sp)
d.rounded_rectangle([S * 0.1, S * 0.1, S * 0.9, S * 0.9], radius=S * 0.2, fill=EMERALD)
arch_with_mosque(sp, (S * 0.26, S * 0.22, S * 0.74, S * 0.8))
save(sp, "splash_logo.png", 768)

# 4) short soft chime (original, synthesized) -> iOS notification sound (< 30 s)
rate, dur = 44100, 4.0
notes = [(659.25, 0.0), (783.99, 0.35), (987.77, 0.7)]  # E5 G5 B5
frames = bytearray()
for i in range(int(rate * dur)):
    t = i / rate
    v = 0.0
    for f, start in notes:
        if t >= start:
            tt = t - start
            v += math.sin(2 * math.pi * f * tt) * math.exp(-tt * 1.6) * 0.28
            v += math.sin(2 * math.pi * f * 2 * tt) * math.exp(-tt * 3.0) * 0.05
    frames += struct.pack("<h", int(max(-1, min(1, v)) * 32000))
snd = Path(__file__).resolve().parent.parent / "assets" / "sounds"
snd.mkdir(parents=True, exist_ok=True)
with wave.open(str(snd / "chime.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(bytes(frames))
print("ok")
