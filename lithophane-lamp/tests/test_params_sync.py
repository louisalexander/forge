"""The base (OpenSCAD) and the shade (Python) must agree on the numbers they share."""
import pathlib, re
import pytest
import layout

SCAD = pathlib.Path(__file__).resolve().parent.parent / "lamp_base.scad"
PLACEHOLDERS = ["puck_d", "puck_h", "plug_pass_d"]

def _lines():
    return {m.group(1): (float(m.group(2)), line)
            for line in SCAD.read_text().splitlines()
            if (m := re.match(r"^(\w+)\s*=\s*(-?[\d.]+)\s*;", line))}

@pytest.mark.parametrize("name", ["shade_w", "shade_d", "tip_r", "t_max", "collar_bottom"])
def test_shared_numbers_match(name):
    assert _lines()[name][0] == getattr(layout.Params(), name)

@pytest.mark.parametrize("name", PLACEHOLDERS)
def test_unmeasured_light_sizes_are_marked(name):
    assert "placeholder" in _lines()[name][1]

def test_puck_pocket_leaves_a_wall_to_the_groove_and_a_floor():
    v = {k: x[0] for k, x in _lines().items()}
    wall = v["shade_d"] / 2 - v["t_max"] - v["groove_clear"] - (v["puck_d"] + v["puck_clear"]) / 2
    assert wall >= 1.6
    assert v["base_h"] - v["puck_h"] - v["cord_h"] >= 1.6

def test_light_height_is_the_top_of_the_base():
    assert layout.Params().light_z == _lines()["collar_bottom"][0]

def test_shade_height_matches():
    assert _lines()["shade_h"][0] == layout.Params().shade_h

def test_cap_plug_fits_the_rim_and_keeps_a_rounded_tip():
    v = {k: x[0] for k, x in _lines().items()}
    assert 0.1 <= v["cap_clear"] <= 0.4
    assert v["cap_plug_h"] >= layout.Params().rim_top          # reaches below the rim it locates on
    assert v["tip_r"] - v["t_max"] - v["cap_clear"] - v["cap_plug_w"] > 0.5   # the plug's inner tip radius
    assert v["cap_t"] >= 2.0 and v["cap_over"] >= v["cap_chamfer"]
