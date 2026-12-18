"""Tests added by the whole-branch review: each one failed before its fix."""
import pathlib, struct, subprocess
import numpy as np, pytest
from PIL import Image
import layout

HERE = pathlib.Path(__file__).resolve().parent.parent


def _make(*args):
    return subprocess.run(["make", "-n", *args], cwd=HERE, capture_output=True, text=True, check=True).stdout


def _components(path):
    raw = path.read_bytes()
    n = struct.unpack("<I", raw[80:84])[0]
    tri = np.frombuffer(raw[84:], dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")], count=n)["v"]
    _, idx = np.unique(np.round(tri.reshape(-1, 3), 3), axis=0, return_inverse=True)
    idx = idx.reshape(-1, 3)
    parent = np.arange(idx.max() + 1)
    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]; a = parent[a]
        return a
    for a, b, c in idx:
        ra, rb, rc = find(a), find(b), find(c)
        parent[rb] = ra; parent[rc] = ra
    return len({find(i) for i in range(len(parent))})


def test_groove_fit_test_is_two_separate_pieces():
    assert _components(HERE / "lamp_groove_end.stl") == 2


def test_resizing_rebuilds_the_base():
    out = _make("SHADE_W=170")
    assert "shade_w=170" in out and "lamp_base.stl" in out


def test_picture_follows_the_shade_width():
    assert (layout.Params().photo_w, layout.Params().face_w) == (150, 120)
    wide = layout.Params(shade_w=170)
    assert (wide.photo_w, wide.face_w) == (170, 140)
    assert layout.Params(shade_w=170, photo_w=150).face_w == 120
    assert layout.Params(face_w=100).face_w == 100


def test_no_ledge_under_the_rim_or_anywhere_on_the_plain_wall():
    p = layout.Params()
    t = layout.thickness_map(p, Image.new("RGB", (300, 200), (128, 128, 128)))
    z, s = layout.grid(p)
    back = t[:, np.abs(s) > 90]
    grow = np.diff(back, axis=0) / np.diff(z)[:, None]        # mm outwards per mm up
    assert grow.max() <= 1.0 + 1e-6                            # never steeper than 45 degrees


def test_falloff_compensation_keeps_the_shadows():
    # A dark grey picture (b = 0.15) must not be flattened onto the thickest wall where the faces are.
    p = layout.Params(sky_pull=0, local_contrast=0)
    t = layout.thickness_map(p, Image.new("RGB", (300, 200), (38, 38, 38)))
    z, s = layout.grid(p)
    z0, z1 = layout.zones(p)["photo"]
    face = t[np.ix_((z > z0 + 3) & (z < z1 - 3), np.abs(s) < p.face_w / 2)]
    assert (face >= p.t_max - 1e-3).mean() < 0.05
    flat = layout.thickness_map(layout.Params(sky_pull=0, local_contrast=0, falloff_comp=0),
                                Image.new("RGB", (300, 200), (128, 128, 128)))
    mid = layout.thickness_map(p, Image.new("RGB", (300, 200), (128, 128, 128)))
    c = (np.argmin(np.abs(z - (z0 + z1) / 2)), len(s) // 2)
    assert mid[c] - flat[c] < 0.35                             # the centre gives up little range


def test_tone_test_range_survives_old_argparse():
    out = _make("tone-test", "TONE=-28,45,58,96")
    assert "--tone-test=-28,45,58,96" in out


def test_mask_belongs_to_its_photo(tmp_path):
    for name in ("a.jpg", "a_mask.png", "b.jpg"):
        (tmp_path / name).write_bytes(b"")
    assert f"--mask {tmp_path}/a_mask.png" in _make("preview", f"PHOTO={tmp_path}/a.jpg")
    assert "--mask" not in _make("preview", f"PHOTO={tmp_path}/b.jpg")
    assert f"{tmp_path}/b_mask.png" in _make("mask", f"PHOTO={tmp_path}/b.jpg")
