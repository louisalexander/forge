"""The cap as OpenSCAD builds it: printed top face down, plug up."""
import pathlib, shutil, subprocess
import numpy as np
import pytest
import print_file

ROOT = pathlib.Path(__file__).resolve().parent.parent

@pytest.fixture(scope="module")
def cap(tmp_path_factory):
    if not shutil.which("openscad"):
        pytest.skip("openscad not installed")
    out = tmp_path_factory.mktemp("cap") / "cap.stl"
    subprocess.run(["openscad", "--backend=manifold", "--export-format=binstl", "-D", 'part="cap"',
                    "-o", str(out), str(ROOT / "lamp_base.scad")], check=True, capture_output=True)
    return print_file.read_stl(out)[0]

def test_cap_overhangs_the_shade_by_2_mm_and_stands_8_mm(cap):
    size = cap.max(0) - cap.min(0)
    assert size == pytest.approx([154, 74, 8], abs=0.05)
    assert cap.min(0)[2] == pytest.approx(0, abs=1e-3)

def test_plug_is_the_opening_less_the_clearance(cap):
    ring = cap[np.isclose(cap[:, 2], 7.41, atol=1e-3)]     # where the 0.6 lead-in starts
    # the shade outline shrunk by t_max + cap_clear = 3.0 each side
    assert np.abs(ring[:, 0]).max() == pytest.approx(72.0, abs=0.05)
    assert np.abs(ring[:, 1]).max() == pytest.approx(32.0, abs=0.05)
