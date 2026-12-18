import numpy as np, pytest, struct
import layout, mesh, standin

P = layout.Params(pitch=1.0, relief="inside")      # coarse: fast tests

@pytest.fixture(scope="module")
def built():
    img, mask = standin.picture()
    t = layout.thickness_map(P, img, mask)
    return t, *mesh.shade(P, t)

def test_watertight_and_outward(built):
    t, v, f = built
    assert mesh.is_watertight(f) and mesh.volume(v, f) > 0

def test_volume_matches_the_map(built):
    t, v, f = built
    mid_wall = P.outline.offset(-t.mean() / 2)                # centreline of an average wall
    expect = t.mean() * mid_wall.length * P.shade_h
    assert mesh.volume(v, f) == pytest.approx(expect, rel=0.03)

def test_relief_is_on_the_inside(built):
    # The outside is the plain outline all the way up, so the unlit lamp shows no picture;
    # every vertex between the two end rings is on the bore side, its wall thickness in from the outline.
    t, v, f = built
    skin = P.outline.polygon(4000)
    mid = v[(v[:, 2] > 20) & (v[:, 2] < 120)][::5]
    d = np.min(np.linalg.norm(mid[:, None, :2] - skin[None], axis=2), axis=1)
    assert len(mid) > 1000 and d.min() >= 0.6 - 0.05 and d.max() <= 2.8 + 0.02

def test_extents(built):
    t, v, f = built
    assert v[:, 2].min() == 0 and v[:, 2].max() == pytest.approx(130)
    assert np.ptp(v[:, 0]) == pytest.approx(150, abs=0.05)      # collar is full thickness
    assert np.ptp(v[:, 1]) == pytest.approx(70, abs=0.05)

def test_wall_never_thinner_than_t_min(built):
    t, v, f = built
    skin = P.outline.polygon(4000)
    d = np.min(np.linalg.norm(v[::7, None, :2] - skin[None], axis=2), axis=1)
    inner = d[d > 0.1]                                          # outside vertices measure ~0 against a 4000-gon
    assert d.max() <= 2.8 + 0.02 and inner.min() >= 0.6 - 0.05 and len(inner) > len(d) / 2

def test_tone_test_piece(built):
    t, _, _ = built
    v, f = mesh.shade(P, t, s_range=(-35, 35), z_range=(8, 70))
    assert mesh.is_watertight(f) and mesh.volume(v, f) > 0
    assert v[:, 1].min() == pytest.approx(-35, abs=0.01)        # the smooth outside: the front of the outline
    assert v[:, 2].min() == 0 and v[:, 2].max() == pytest.approx(62)

def test_holes_are_detected():
    f = np.array([[0, 1, 2], [0, 2, 3], [0, 3, 1]])           # a tetrahedron missing one face
    assert not mesh.is_watertight(f)
    assert mesh.is_watertight(np.vstack([f, [[1, 3, 2]]]))

def test_stl_roundtrip(tmp_path, built):
    t, v, f = built
    p = tmp_path / "s.stl"; mesh.write_stl(str(p), v, f)
    raw = p.read_bytes()
    assert struct.unpack("<I", raw[80:84])[0] == len(f) and len(raw) == 84 + 50 * len(f)

def test_columns_follow_the_outline(built):
    # Column j of the map belongs at arc length s[j] of the outside outline; the bore point is straight
    # behind it. (Measuring s along the shorter bore instead shifts the picture and kinks the back.)
    t, v, f = built
    z, s = layout.grid(P)
    want, _ = P.outline.sample(s)
    assert v[:len(s), :2] == pytest.approx(want, abs=1e-3)      # bottom row of the collar: t = t_max
    bore, _ = layout.wall_frame(P)
    step = np.linalg.norm(np.diff(np.vstack([bore, bore[:1]]), axis=0), axis=1)
    assert step.max() < 1.05 * P.pitch

def test_relief_outside_keeps_the_bore_smooth():
    p = layout.Params(pitch=1.0, relief="outside")
    img, mask = standin.picture()
    t = layout.thickness_map(p, img, mask)
    v, f = mesh.shade(p, t)
    assert mesh.is_watertight(f) and mesh.volume(v, f) > 0
    mid_wall = p.outline.offset(-(p.t_max - t.mean() / 2))
    assert mesh.volume(v, f) == pytest.approx(t.mean() * mid_wall.length * p.shade_h, rel=0.03)
    skin = p.outline.polygon(4000)
    mid = v[(v[:, 2] > 20) & (v[:, 2] < 120)][::5]
    d = np.min(np.linalg.norm(mid[:, None, :2] - skin[None], axis=2), axis=1)
    assert len(mid) > 1000 and d.max() <= p.t_max - p.t_min + 0.05      # the relief: at most 2.2 in from the outline
    assert np.ptp(v[:, 0]) == pytest.approx(150, abs=0.05)               # the collar still fills the groove
    piece, pf = mesh.shade(p, t, s_range=(-35, 35), z_range=(8, 70))
    assert mesh.is_watertight(pf) and mesh.volume(piece, pf) > 0

def test_relief_must_be_inside_or_outside():
    with pytest.raises(ValueError):
        layout.Params(relief="sideways")
