"""The shade laid flat: wall thickness over (z, s), from a photo and a name.

Rows run up the shade (row 0 on the bed), columns run along the outline (see outline.py); the
column at s = 0 is the middle of the front face. Thickness is measured inwards from the outside outline.
"""
from dataclasses import dataclass
from typing import Optional
import functools

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

import tone
from outline import Outline

FEATHER_S = 12.0        # mm at each side of the picture, blending into the plain wall
FEATHER_Z = 2.0         # mm at its top and bottom
RIM_SLOPE = 0.8         # mm outwards per mm up under the rim: 39 degrees from vertical
MIN_STROKE = 1.2        # mm, narrowest letter stroke a 0.4 nozzle prints cleanly


@dataclass
class Params:
    shade_w: float = 150.0          # point to point, outside
    shade_d: float = 70.0           # front to back at the middle, outside
    tip_r: float = 6.0
    shade_h: float = 130.0
    t_min: float = 0.6              # brightest wall
    t_max: float = 2.8              # thickest wall: collar and rim
    t_dark: Optional[float] = None  # darkest wall in the picture; default: t_max. Thinner is crisper, with less contrast
    t_plain: float = 1.2            # plain glow
    relief: str = "outside"         # which side the picture's relief is on: "inside" (plain outside) or "outside" (crisper)
    t_band: float = 2.2             # name band background
    photo_w: Optional[float] = None # along the front face, feather included; default: shade_w
    face_w: Optional[float] = None  # faces stay inside this; default: photo_w - 30
    photo_h: float = 96.0
    name_band_h: float = 16.0
    collar_bottom: float = 8.0
    rim_top: float = 3.0
    pitch: float = 0.25
    tau: float = 1.0                # mm of white PLA that cuts the light to 1/e
    falloff_comp: float = 0.25      # 0..1, how far to even out the light's fall-off up the shade
    name: str = "Alexander"
    back_text: str = ""             # a caption low on the back face, in a band like the name's; "" for none
    back_w: float = 120.0           # width of that band along the back face
    font: str = "/System/Library/Fonts/Supplemental/Baskerville.ttc"
    font_style: str = "SemiBold"   # the face inside a font collection (.ttc); "" takes its first
    light_z: float = 8.0            # the LED puck's face above the shade's bottom: the top of the base
    light_d: float = 50.0           # lit diameter of the puck
    bounce: float = 0.5             # light scattered round inside the shade, against the direct peak; a guess
    bg_soften: float = 0.6
    bg_plain: float = 0.0           # 0..1, how far the background (all but the people) becomes one flat tone; needs a mask
    bg_level: Optional[float] = None  # that tone, 0..1; default: the plain wall's, so the people stand on the plain glow
    sky_pull: float = 0.5
    local_contrast: float = 0.5
    sharpen: float = 0.0            # extra edge contrast, to make up for the blur of light spreading in the wall
    sharpen_mm: float = 0.8         # the size of detail it acts on

    def __post_init__(self):
        if self.photo_w is None:
            self.photo_w = self.shade_w
        if self.face_w is None:
            self.face_w = self.photo_w - 30.0
        if self.relief not in ("inside", "outside"):
            raise ValueError(f'relief must be "inside" or "outside", not "{self.relief}"')
        if self.t_dark is None:
            self.t_dark = self.t_max
        if not self.t_min < self.t_dark <= self.t_max:
            raise ValueError(f"t_dark ({self.t_dark:g}) must be above t_min ({self.t_min:g}) "
                             f"and no more than t_max ({self.t_max:g})")

    @property
    def outline(self) -> Outline:
        return Outline(self.shade_w, self.shade_d, self.tip_r)

    @property
    def bore(self) -> Outline:
        return self.outline.offset(-self.t_max)


def grid(p: Params):
    """(z, s): heights of the rows and arc lengths of the columns."""
    nz = round(p.shade_h / p.pitch) + 1
    length = p.outline.length
    ns = round(length / p.pitch)
    return np.linspace(0.0, p.shade_h, nz), (np.arange(ns) - ns // 2) * (length / ns)


def wall_frame(p: Params, s=None):
    """Bore points (n, 2) and outward normals (n, 2) for the columns at arc lengths s (default: all).

    s is measured along the outside outline; each bore point is straight behind its outline point.
    """
    pts, nrm = p.outline.sample(grid(p)[1] if s is None else s)
    return pts - p.t_max * nrm, nrm


def zones(p: Params) -> dict:
    """z ranges of the bands, bottom up."""
    edges = [0.0, p.collar_bottom, p.collar_bottom + 2.0]
    edges.append(edges[-1] + p.name_band_h)
    edges.append(edges[-1] + 3.0)
    edges.append(edges[-1] + p.photo_h)
    edges += [p.shade_h - p.rim_top, p.shade_h]
    if edges[-3] > edges[-2]:
        raise ValueError(f"bands need {edges[-3] + p.rim_top:g} mm but shade_h is {p.shade_h:g}")
    names = ["collar", "margin", "name", "gap", "photo", "margin_top", "rim"]
    return {n: (a, b) for n, a, b in zip(names, edges, edges[1:])}


@functools.lru_cache(maxsize=None)
def _faces(path: str) -> tuple:
    """Style names of the faces in a font file, in index order; empty if it cannot be read."""
    out = []
    for i in range(64):
        try:
            out.append(ImageFont.truetype(path, 20, index=i).getname()[1])
        except OSError:
            break
    return tuple(out)


def _font(p: Params, size: float):
    faces = _faces(p.font)
    if not faces:                                           # no such font here: Pillow's own
        return ImageFont.load_default(max(1, round(size)))
    index = 0
    if p.font_style:
        if p.font_style not in faces:
            raise ValueError(f'{p.font} has no style "{p.font_style}"; it has: {", ".join(faces)}')
        index = faces.index(p.font_style)
    return ImageFont.truetype(p.font, max(1, round(size)), index=index)


def name_mask(p: Params, cols: int, rows: int) -> np.ndarray:
    """Bool (rows, cols), True on the letters of p.name; row 0 at the top."""
    return text_mask(p, p.name, cols, rows)


def back_columns(p: Params) -> np.ndarray:
    """Columns of the back band, left to right as read from behind: they run on across the map's seam."""
    s = grid(p)[1]
    half = p.outline.length / 2
    return np.concatenate([np.where(s >= half - p.back_w / 2)[0], np.where(s < -half + p.back_w / 2)[0]])


def text_mask(p: Params, text: str, cols: int, rows: int) -> np.ndarray:
    """Bool (rows, cols), True on the letters of text, sized to a band name_band_h high; row 0 at the top."""
    mm_per_px = p.name_band_h / rows
    probe = 200
    box = _font(p, probe).getbbox("H")
    size = probe * 0.6 * rows / (box[3] - box[1])          # cap height 60 % of the band
    width = _font(p, size).getlength(text)
    if width > 0.9 * cols:
        size *= 0.9 * cols / width
    font = _font(p, size)
    x = (cols - font.getlength(text)) / 2
    cap = font.getbbox("H")
    y = (rows - (cap[3] - cap[1])) / 2 - cap[1]            # caps centred in the band
    k = int(MIN_STROKE / 2 / mm_per_px)                    # erosion radius in pixels
    out = np.zeros((rows, cols), dtype=bool)
    for i, ch in enumerate(text):
        if ch.isspace():
            continue
        glyph = Image.new("L", (cols, rows), 0)
        ImageDraw.Draw(glyph).text((x + font.getlength(text[:i]), y), ch, fill=255, font=font)
        g = np.asarray(glyph) > 127
        if k > 0 and not (np.asarray(glyph.filter(ImageFilter.MinFilter(2 * k + 1))) > 127).any():
            raise ValueError(f'"{text}" does not fit its band: strokes would be under {MIN_STROKE} mm. '
                             "Use shorter text, a wider band (photo_w, back_w) or a taller name_band_h.")
        out |= g
    return out


def falloff(p: Params) -> np.ndarray:
    """Relative light reaching each wall point; max 1. The source is a flat LED puck in the base
    shining up (a disc on the axis), plus an even share bounced round inside the white shade."""
    z, s = grid(p)
    pts, nrm = wall_frame(p)
    dz = np.clip(z - p.light_z, 0, None)[:, None]
    g = np.zeros((len(z), len(s)))
    for r, n in ((0.0, 1), (p.light_d / 4, 6), (p.light_d / 2, 12)):
        for a in np.arange(n) * 2 * np.pi / n:
            v = pts - r * np.array([np.cos(a), np.sin(a)])      # puck point -> wall point, horizontal
            d2 = (v ** 2).sum(axis=1)[None, :] + dz ** 2
            # the puck sends cos (dz / d), the wall receives cos (v.n / d), both over d^2
            g += dz * np.clip((v * nrm).sum(axis=1), 0, None)[None, :] / d2 ** 2
    return (g / g.max() + p.bounce) / (1 + p.bounce)


def _ramp(x, lo, hi, width):
    """1 inside [lo + width, hi - width], 0 outside [lo, hi], raised cosine between."""
    e = np.clip(np.minimum(x - lo, hi - x) / width, 0.0, 1.0)
    return 0.5 - 0.5 * np.cos(np.pi * e)


def thickness_map(p: Params, img: Image.Image, mask=None, crop=None) -> np.ndarray:
    """Wall thickness, float32 (nz, ns), row 0 at the bottom."""
    z, s = grid(p)
    zn = zones(p)
    t = np.full((len(z), len(s)), p.t_plain, dtype=np.float64)
    js = np.where(np.abs(s) <= p.photo_w / 2)[0]
    side = _ramp(s[js], -p.photo_w / 2, p.photo_w / 2, FEATHER_S)

    def place(z0, z1, values_for, cols=js, across=side):
        rows = np.where((z >= z0) & (z <= z1))[0]
        w = _ramp(z[rows], z0, z1, FEATHER_Z)[:, None] * across[None, :]
        block = values_for(rows)
        t[np.ix_(rows, cols)] = p.t_plain + w * (block - p.t_plain)

    level = p.bg_level
    if level is None:
        level = float(np.clip(tone.brightness_of(p.t_plain, p.t_min, p.t_dark, p.tau), 0, 1))

    def photo(rows):
        b = tone.prepare(img, (len(js), len(rows)), crop=crop, mask=mask, bg_soften=p.bg_soften,
                         sky_pull=p.sky_pull, local_contrast=p.local_contrast,
                         sharpen=p.sharpen, sharpen_px=p.sharpen_mm / p.pitch,
                         bg_plain=p.bg_plain, bg_level=level)[::-1]
        tr = tone.transmission(tone.thickness(b, p.t_min, p.t_dark, p.tau), p.tau)
        if p.falloff_comp > 0:
            g = falloff(p)[np.ix_(rows, js)]
            # Level towards the typical light in the face zone, not its dimmest corner: brighter spots
            # get a little more wall, dimmer ones a little less, and little tonal range is given up.
            g_ref = np.median(g[:, np.abs(s[js]) <= p.face_w / 2])
            tr = tr * (g_ref / g) ** p.falloff_comp
        tr = np.clip(tr, np.exp(-p.t_dark / p.tau), np.exp(-p.t_min / p.tau))
        return -p.tau * np.log(tr)

    def band(text, cols):
        return lambda rows: letters(text_mask(p, text, cols, len(rows)))

    def letters(m):
        soft = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.3 / p.pitch / 2))
        m = (np.asarray(soft, dtype=np.float64) / 255.0)[::-1]
        return p.t_band + m * (p.t_min - p.t_band)

    place(*zn["photo"], photo)
    place(*zn["name"], band(p.name, len(js)))
    if p.back_text:
        bj = back_columns(p)
        place(*zn["name"], band(p.back_text, len(bj)), bj, _ramp(np.arange(len(bj)) * p.pitch, 0, p.back_w, FEATHER_S))
    t[z <= zn["collar"][1]] = p.t_max
    t[z >= zn["rim"][0]] = p.t_max
    # The rim is thicker than the wall under it and grows outwards. Lead up to it at RIM_SLOPE so it
    # prints without support instead of as a ledge.
    under = np.where((z > zn["rim"][0] - (p.t_max - p.t_min) / RIM_SLOPE) & (z < zn["rim"][0]))[0]
    lead = p.t_max - (zn["rim"][0] - z[under]) * RIM_SLOPE
    t[under] = np.maximum(t[under], lead[:, None])
    return t.astype(np.float32)
