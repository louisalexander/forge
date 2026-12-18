"""Photo -> brightness (0..1) -> wall thickness.

A lithophane is read by transmitted light: transmission falls off as exp(-t / tau), and the eye
reads brightness roughly as transmission ** (1 / 2.2). Thickness is chosen so that perceived
brightness follows the picture linearly between the thickest and thinnest wall.
"""
import numpy as np
from PIL import Image, ImageFilter, ImageOps, UnidentifiedImageError

GAMMA = 2.2


def load_photo(path: str) -> Image.Image:
    """Open a photo as upright 8-bit RGB, whatever mode it was stored in."""
    try:
        img = Image.open(path)
        img.load()
    except (UnidentifiedImageError, OSError) as e:
        raise ValueError(f"cannot read {path}: {e}. Export a JPEG or PNG of the photo and use that.") from e
    img = ImageOps.exif_transpose(img)
    if img.mode[0] in "IF":                               # 16-bit, 32-bit or float: scale to 8 bits
        a = np.asarray(img, dtype=np.float64)
        top = a.max() if a.max() > 255 else 255.0
        img = Image.fromarray((a * (255.0 / top)).astype(np.uint8), "L")
    if img.mode in ("RGBA", "LA", "PA"):                  # flatten transparency onto white
        img = img.convert("RGBA")
        bg = Image.new("RGBA", img.size, (255, 255, 255, 255))
        img = Image.alpha_composite(bg, img)
    return img.convert("RGB")


def _box(size, target, crop):
    """The largest box of the target shape, centred in `crop` (fractions) of an image of `size`."""
    w, h = size
    l, t, r, b = crop if crop else (0.0, 0.0, 1.0, 1.0)
    l, t, r, b = l * w, t * h, r * w, b * h
    aspect = target[0] / target[1]
    bw, bh = r - l, b - t
    if bw / bh > aspect:
        nw, nh = bh * aspect, bh
    else:
        nw, nh = bw, bw / aspect
    cx, cy = (l + r) / 2, (t + b) / 2
    return (cx - nw / 2, cy - nh / 2, cx + nw / 2, cy + nh / 2)


def _blur(a: np.ndarray, radius: float) -> np.ndarray:
    img = Image.fromarray(np.clip(a * 255.0, 0, 255).astype(np.uint8), "L")
    return np.asarray(img.filter(ImageFilter.GaussianBlur(radius)), dtype=np.float32) / 255.0


def prepare(img, size, crop=None, mask=None, bg_soften=0.6, sky_pull=0.5, local_contrast=0.5,
            sharpen=0.0, sharpen_px=3.0, bg_plain=0.0, bg_level=0.6) -> np.ndarray:
    """Brightness map, float32 (rows, cols) in 0..1, row 0 at the top. `size` is (cols, rows).

    `crop` is (left, top, right, bottom) as fractions of the photo. `mask` is white on the people;
    it may be any pixel size and is stretched to the photo.
    """
    cols, rows = size
    box = _box(img.size, size, crop)
    rgb = np.asarray(img.convert("RGB").resize((cols, rows), Image.LANCZOS, box=box), dtype=np.float32) / 255.0
    v = rgb @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)

    m = None
    if mask is not None:
        m = mask.convert("L").resize(img.size, Image.BILINEAR).resize((cols, rows), Image.BILINEAR, box=box)
        m = np.asarray(m, dtype=np.float32) / 255.0

    if m is not None and bg_soften > 0:
        soft = _blur(v, 0.015 * cols)
        bg = v + bg_soften * (soft - v) + 0.25 * bg_soften
        v = m * v + (1 - m) * bg

    if sky_pull > 0:
        top = max(1, rows // 3)
        p90 = float(np.percentile(v, 90))
        sky = v[:top]
        v[:top] = np.where(sky > p90, p90 + (sky - p90) * (1 - sky_pull), sky)

    if local_contrast > 0:
        detail = v - _blur(v, 0.04 * cols)
        v = v + local_contrast * detail * (m if m is not None else 1.0)

    if m is not None and bg_plain > 0:                     # everything but the people -> one flat tone
        v = v + (1 - m) * bg_plain * (bg_level - v)

    if sharpen > 0:
        # The wall itself blurs the picture (light spreads sideways on its way through), most of all
        # with the relief on the inside. Exaggerate fine detail beforehand to make up for it.
        v = v + sharpen * (v - _blur(v, sharpen_px))

    return np.clip(v, 0.0, 1.0).astype(np.float32)


def transmission(t, tau: float):
    return np.exp(-np.asarray(t, dtype=np.float64) / tau)


def brightness_of(t, t_min: float, t_max: float, tau: float):
    """The brightness (0..1) that `thickness` turns into a wall t thick."""
    lum = lambda x: np.exp(-np.asarray(x, dtype=np.float64) / tau) ** (1 / GAMMA)
    return (lum(t) - lum(t_max)) / (lum(t_min) - lum(t_max))


def thickness(b, t_min: float, t_max: float, tau: float) -> np.ndarray:
    """Wall thickness for brightness b (0 = darkest = t_max, 1 = brightest = t_min)."""
    b = np.clip(np.asarray(b, dtype=np.float64), 0.0, 1.0)
    lum_dark = np.exp(-t_max / tau) ** (1 / GAMMA)
    lum_bright = np.exp(-t_min / tau) ** (1 / GAMMA)
    lum = lum_dark + b * (lum_bright - lum_dark)
    return -GAMMA * tau * np.log(lum)
