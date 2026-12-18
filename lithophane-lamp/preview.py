"""What the lit shade should look like: light through the wall, as the eye reads it, warm tinted."""
import numpy as np
from PIL import Image

import layout
import tone

PX_PER_MM = 4
TINT = np.array([255, 196, 120], dtype=np.float64)       # a warm white LED through white PLA
GROUND = np.array([10, 8, 6], dtype=np.float64)


def _lum(p, t) -> np.ndarray:
    """Perceived brightness (nz, ns), row 0 at the bottom; the brightest photo pixel is 1."""
    z, s = layout.grid(p)
    lum = (layout.falloff(p) * tone.transmission(t, p.tau)) ** (1 / tone.GAMMA)
    z0, z1 = layout.zones(p)["photo"]
    ref = lum[np.ix_((z >= z0) & (z <= z1), np.abs(s) <= p.photo_w / 2)].max()
    return np.clip(lum / ref, 0.0, 1.0)


def _image(lum, size) -> Image.Image:
    rgb = GROUND + lum[::-1, :, None] * (TINT - GROUND)   # row 0 of the picture is the top of the shade
    return Image.fromarray(rgb.astype(np.uint8), "RGB").resize(size, Image.LANCZOS)


def unrolled(p, t) -> Image.Image:
    """The whole wall laid flat, front face in the middle."""
    return _image(_lum(p, t), (round(p.outline.length * PX_PER_MM), round(p.shade_h * PX_PER_MM)))


def back(p, t) -> Image.Image:
    """The lamp seen square-on from behind."""
    return front(p, t, behind=True)


def front(p, t, behind=False) -> Image.Image:
    """The lamp seen square-on from the front: the picture narrows towards the two points."""
    z, s = layout.grid(p)
    lum = _lum(p, t)
    if behind:                                             # half a turn: the back face comes to the middle,
        lum = np.roll(lum, len(s) // 2, axis=1)            # still left to right for whoever stands behind
    length = p.outline.length
    dense = np.linspace(-length / 4, length / 4, 4001)     # the front half, point to point
    x_of_s = p.outline.sample(dense)[0][:, 0]
    wpx = round(p.shade_w * PX_PER_MM)
    x = (np.arange(wpx) + 0.5) / PX_PER_MM - p.shade_w / 2
    col = (np.interp(x, x_of_s, dense) - s[0]) / (s[1] - s[0])   # fractional column for each pixel
    c0 = np.clip(np.floor(col).astype(int), 0, len(s) - 2)
    f = (col - c0)[None, :]
    return _image(lum[:, c0] * (1 - f) + lum[:, c0 + 1] * f, (wpx, round(p.shade_h * PX_PER_MM)))


def sheet(p, t) -> Image.Image:
    """Front view, back view and unrolled wall side by side."""
    views = [front(p, t), back(p, t), unrolled(p, t)]
    gap = 10 * PX_PER_MM
    out = Image.new("RGB", (sum(v.width for v in views) + (len(views) + 1) * gap, views[0].height + 2 * gap),
                    tuple(int(c) for c in GROUND))
    x = gap
    for v in views:
        out.paste(v, (x, gap))
        x += v.width + gap
    return out
