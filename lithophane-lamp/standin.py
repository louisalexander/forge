"""A drawn stand-in for the family photo, so the public pictures show no real person.

Four simple head-and-shoulders figures before layered hills and a pale sky, plus the people mask.
"""
import math
from PIL import Image, ImageDraw, ImageFilter


def _figure(d, m, cx, base, scale, shirt, skin, hair):
    """One figure: shoulders, neck, head, hair, a simple face. Drawn on picture `d` and mask `m`."""
    sw, sh = 150 * scale, 190 * scale                     # shoulder half-width, torso height
    hr = 62 * scale                                       # head radius
    hy = base - sh - hr * 1.25                            # head centre
    for draw, c_shirt, c_skin, c_hair in ((d, shirt, skin, hair), (m, 255, 255, 255)):
        draw.rounded_rectangle([cx - sw, base - sh, cx + sw, base + 40], radius=70 * scale, fill=c_shirt)
        draw.rectangle([cx - 22 * scale, hy + hr * 0.6, cx + 22 * scale, base - sh + 20], fill=c_skin)
        draw.ellipse([cx - hr * 1.12, hy - hr * 1.22, cx + hr * 1.12, hy + hr * 0.5], fill=c_hair)
        draw.ellipse([cx - hr, hy - hr, cx + hr, hy + hr * 1.1], fill=c_skin)
    dark = max(0, skin - 110)
    for ex in (-0.38, 0.38):
        d.ellipse([cx + ex * hr - 7 * scale, hy - 2 * scale, cx + ex * hr + 7 * scale, hy + 12 * scale], fill=dark)
    d.arc([cx - 0.42 * hr, hy + 0.1 * hr, cx + 0.42 * hr, hy + 0.7 * hr], 20, 160, fill=dark, width=max(2, int(5 * scale)))
    d.pieslice([cx - hr * 1.12, hy - hr * 1.22, cx + hr * 1.12, hy + hr * 0.3], 180, 360, fill=hair)


def picture(size=(1600, 1200)):
    """(picture, mask): an RGB image and an L mask, white on the figures."""
    w, h = size
    img = Image.new("L", size, 0)
    d = ImageDraw.Draw(img)
    for y in range(h):                                    # sky: pale at the horizon, a little deeper above
        d.line([(0, y), (w, y)], fill=int(235 - 60 * max(0.0, 1 - y / (0.45 * h))))
    d.ellipse([0.68 * w, 0.10 * h, 0.80 * w, 0.26 * h], fill=255)
    for k, (level, grey, amp, freq) in enumerate([(0.42, 170, 0.035, 2.1), (0.52, 135, 0.05, 3.3), (0.64, 100, 0.04, 5.2)]):
        pts = [(0, h)]
        for i in range(0, 101):
            x = i / 100
            pts.append((x * w, h * (level + amp * math.sin(freq * math.pi * x + k) + 0.012 * math.sin(23 * x + 2 * k))))
        d.polygon(pts + [(w, h)], fill=grey)
    mask = Image.new("L", size, 0)
    m = ImageDraw.Draw(mask)
    u = w / 1600
    for cx, scale, shirt, skin, hair in [(0.20, 0.92, 150, 205, 60), (0.40, 1.08, 200, 180, 40),
                                         (0.61, 1.02, 90, 215, 110), (0.81, 1.12, 235, 190, 75)]:
        _figure(d, m, cx * w, h, scale * u, shirt, skin, hair)
    return img.filter(ImageFilter.GaussianBlur(1.2 * u)).convert("RGB"), mask.filter(ImageFilter.GaussianBlur(2 * u))
