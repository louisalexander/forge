"""Wrap the unrolled thickness map along the outline into a closed triangle mesh, and write STL."""
import numpy as np

import layout


def shade(p, t, s_range=None, z_range=None):
    """Vertices (n, 3) float32 and triangles (m, 3) int32, facing outwards.

    The whole shade (a closed ring) when both ranges are None. Otherwise the piece of it inside
    `s_range` and `z_range`, closed by flat side walls and set down on z = 0.
    """
    z, s = layout.grid(p)
    piece = s_range is not None or z_range is not None
    rows = np.arange(len(z)) if z_range is None else np.where((z >= z_range[0]) & (z <= z_range[1]))[0]
    cols = np.arange(len(s)) if s_range is None else np.where((s >= s_range[0]) & (s <= s_range[1]))[0]
    closed = s_range is None                                 # columns wrap round
    nz, ns = len(rows), len(cols)
    pts, nrm = p.outline.sample(s[cols])
    zz = z[rows] - z[rows[0]]
    tt = np.asarray(t, dtype=np.float64)[np.ix_(rows, cols)]

    # One surface carries the relief (a vertex per cell); the other is flat: every row for a piece
    # (its side walls need them), for the whole shade only the bottom and top rings, joined by long quads.
    # relief "inside": the outside is the bare outline, so the unlit lamp looks plain.
    # relief "outside": the inside is the smooth bore, t_max in from the outline, and the picture stands out from it.
    flat = np.arange(nz) if piece else np.array([0, nz - 1])
    every = np.arange(nz)
    inside = p.relief == "inside"
    ro, ri = (flat, every) if inside else (every, flat)       # rows of the outer and the inner surface
    d_out = np.zeros((len(ro), ns)) if inside else p.t_max - tt
    d_in = tt if inside else np.full((len(ri), ns), p.t_max)

    def surface(rws, depth):                                  # points `depth` in from the outline
        a = np.empty((len(rws), ns, 3))
        a[..., :2] = pts[None] - depth[..., None] * nrm[None]
        a[..., 2] = zz[rws][:, None]
        return a.reshape(-1, 3)

    v = np.concatenate([surface(ro, d_out), surface(ri, d_in)]).astype(np.float32)

    def O(k, j): return k * ns + j
    def I(i, j): return len(ro) * ns + i * ns + j

    jn = ns if closed else ns - 1
    j0 = np.arange(jn)
    j1 = (j0 + 1) % ns
    tris = []

    def quads(a, b, c, d):                                   # a-b-c-d anticlockwise seen from outside
        tris.append(np.stack([a, b, c], axis=-1).reshape(-1, 3))
        tris.append(np.stack([a, c, d], axis=-1).reshape(-1, 3))

    k0 = np.arange(len(ro) - 1)[:, None]
    quads(O(k0, j0), O(k0, j1), O(k0 + 1, j1), O(k0 + 1, j0))                    # outside
    i0 = np.arange(len(ri) - 1)[:, None]
    quads(I(i0, j0), I(i0 + 1, j0), I(i0 + 1, j1), I(i0, j1))                    # bore
    top, itop = len(ro) - 1, len(ri) - 1
    quads(O(0, j0), I(0, j0), I(0, j1), O(0, j1))                                # bottom
    quads(O(top, j0), O(top, j1), I(itop, j1), I(itop, j0))                      # top
    if not closed:
        i = np.arange(nz - 1)
        quads(I(i, ns - 1), I(i + 1, ns - 1), O(i + 1, ns - 1), O(i, ns - 1))    # side wall at +s
        quads(I(i, 0), O(i, 0), O(i + 1, 0), I(i + 1, 0))                        # side wall at -s
    return v, np.concatenate(tris).astype(np.int32)


def is_watertight(f) -> bool:
    """Every directed edge appears exactly once, and so does its reverse."""
    f = np.asarray(f, dtype=np.int64)
    a = np.concatenate([f[:, 0], f[:, 1], f[:, 2]])
    b = np.concatenate([f[:, 1], f[:, 2], f[:, 0]])
    n = int(f.max()) + 1
    fwd = a * n + b
    if len(np.unique(fwd)) != len(fwd):
        return False
    return bool(np.array_equal(np.sort(fwd), np.sort(b * n + a)))


def volume(v, f) -> float:
    v = np.asarray(v, dtype=np.float64)
    a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]
    return float(np.einsum("ij,ij->i", a, np.cross(b, c)).sum() / 6.0)


def write_stl(path: str, v, f) -> None:
    """Binary STL."""
    v = np.asarray(v, dtype=np.float32)
    tri = v[np.asarray(f)]
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    length = np.linalg.norm(n, axis=1, keepdims=True)
    n = np.divide(n, length, out=np.zeros_like(n), where=length > 0)
    rec = np.zeros(len(tri), dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("attr", "<u2")])
    rec["n"], rec["v"] = n, tri
    with open(path, "wb") as fh:
        fh.write(b"lithophane-lamp shade".ljust(80, b"\0"))
        fh.write(np.uint32(len(tri)).tobytes())
        fh.write(rec.tobytes())
