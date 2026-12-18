import numpy as np, pytest
from outline import Outline

def test_dimensions():
    o = Outline(150, 70, 6)
    assert o.R == pytest.approx(102.586, abs=0.01)
    assert o.face_len == pytest.approx(163.27, abs=0.05)
    assert o.length == pytest.approx(345.14, abs=0.1)
    p = o.polygon(4000)
    assert np.ptp(p[:, 0]) == pytest.approx(150, abs=0.01)
    assert np.ptp(p[:, 1]) == pytest.approx(70, abs=0.01)

def test_key_points_and_normals():
    o = Outline(150, 70, 6)
    pts, nrm = o.sample(np.array([0, o.length / 4, o.length / 2, -o.length / 4]))
    assert pts == pytest.approx(np.array([[0, -35], [75, 0], [0, 35], [-75, 0]]), abs=1e-6)
    assert nrm == pytest.approx(np.array([[0, -1], [1, 0], [0, 1], [-1, 0]]), abs=1e-6)

def test_smooth_and_wraps():
    o = Outline(150, 70, 6)
    s = np.linspace(0, o.length, 5001)
    pts, nrm = o.sample(s)
    assert np.allclose(pts[0], pts[-1])
    step = np.linalg.norm(np.diff(pts, axis=0), axis=1)
    assert step.max() < 1.001 * o.length / 5000          # arc-length parameter
    assert np.abs(np.diff(nrm, axis=0)).max() < 0.02      # no kinks at the fillets

def test_offset_is_parallel():
    o = Outline(150, 70, 6); b = o.offset(-2.8)
    s = np.linspace(0, o.length, 400, endpoint=False)
    p, n = o.sample(s)
    q = b.polygon(20000)
    d = np.min(np.linalg.norm(p[:, None] - q[None], axis=2), axis=1)
    assert d == pytest.approx(2.8, abs=0.01)
    assert b.tip_r == pytest.approx(3.2)

def test_rejects_impossible_shapes():
    with pytest.raises(ValueError): Outline(150, 70, 40)   # tip_r >= d/2
    with pytest.raises(ValueError): Outline(60, 70, 6)     # deeper than wide
