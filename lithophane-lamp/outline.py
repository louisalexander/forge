"""The lamp's footprint: a pointed oval, two equal circular arcs joined by a fillet at each side.

Frame: the front face is towards -y, +x is the viewer's right. Arc length s = 0 is the middle of
the front face and grows towards +x, anticlockwise seen from above.
"""
import math
import numpy as np


class Outline:
    def __init__(self, w: float, d: float, tip_r: float):
        if not (w > d > 0):
            raise ValueError(f"outline must be wider than deep: w={w}, d={d}")
        if not (0 <= tip_r < d / 2):
            raise ValueError(f"tip_r must be in [0, d/2): tip_r={tip_r}, d={d}")
        self.w, self.d, self.tip_r = w, d, tip_r
        r = tip_r
        xc = w / 2 - r                                    # fillet centres at (+-xc, 0)
        self.R = (xc * xc + d * d / 4 - r * r) / (d - 2 * r)
        yc = self.R - d / 2                               # face arc centres at (0, +-yc)
        a = math.atan2(xc, yc)                            # half-angle of a face, seen from its centre
        self.face_len = 2 * a * self.R
        h = math.pi / 2
        # (centre x, centre y, radius, start angle, sweep), each anticlockwise, in order from s = 0
        self._segs = [
            (0.0, yc, self.R, -h, a),
            (xc, 0.0, r, a - h, math.pi - 2 * a),
            (0.0, -yc, self.R, h - a, 2 * a),
            (-xc, 0.0, r, h + a, math.pi - 2 * a),
            (0.0, yc, self.R, -h - a, a),
        ]
        self._ends = np.cumsum([seg[2] * seg[4] for seg in self._segs])
        self.length = float(self._ends[-1])

    def offset(self, delta: float) -> "Outline":
        """The parallel outline `delta` further out (negative: further in). Same arc centres."""
        return Outline(self.w + 2 * delta, self.d + 2 * delta, self.tip_r + delta)

    def sample(self, s):
        """Points (n, 2) and outward unit normals (n, 2) at arc lengths s (wrapped by `length`)."""
        s = np.mod(np.asarray(s, dtype=float), self.length)
        idx = np.minimum(np.searchsorted(self._ends, s, side="right"), len(self._segs) - 1)
        starts = np.concatenate([[0.0], self._ends[:-1]])
        segs = np.array(self._segs)
        cx, cy, rad, a0, _ = segs[idx].T
        with np.errstate(divide="ignore", invalid="ignore"):
            ang = a0 + np.where(rad > 0, (s - starts[idx]) / rad, 0.0)
        nrm = np.stack([np.cos(ang), np.sin(ang)], axis=-1)
        pts = np.stack([cx, cy], axis=-1) + rad[..., None] * nrm
        return pts, nrm

    def polygon(self, n: int) -> np.ndarray:
        """n evenly spaced points, anticlockwise, starting at the middle of the front face."""
        return self.sample(np.linspace(0, self.length, n, endpoint=False))[0]
