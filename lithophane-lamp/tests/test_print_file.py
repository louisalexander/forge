import json, re, zipfile
import numpy as np, pytest
import layout, mesh, standin, print_file

P = layout.Params(pitch=1.0)                       # coarse: fast tests


@pytest.fixture(scope="module")
def built():
    img, mask = standin.picture()
    return mesh.shade(P, layout.thickness_map(P, img, mask))


def test_seam_paint_is_a_narrow_strip_up_one_pointed_end(built):
    v, f = built
    m = print_file.seam_faces(v, f)
    c = v[f[m]].mean(axis=1)                                   # painted faces' centres
    assert m.any() and np.abs(c[:, 1]).max() <= print_file.SEAM_HALF_W
    assert c[:, 0].min() > P.shade_w / 2 - P.t_max - 0.5       # the +x end only
    assert c[:, 2].min() < 1 and c[:, 2].max() > P.shade_h - 1 # the whole height
    assert not m[v[f].mean(axis=1)[:, 0] < 0].any()


def test_seam_paint_covers_the_outside_and_the_bore(built):
    # Each layer has two outer walls, one round the outside and one round the bore: both get a seam.
    v, f = built
    c = v[f[print_file.seam_faces(v, f)]].mean(axis=1)
    mid = c[(c[:, 2] > 40) & (c[:, 2] < 100)]
    assert mid[:, 0].max() - mid[:, 0].min() > P.t_min - 0.05


def test_stl_round_trip(built, tmp_path):
    v, f = built
    mesh.write_stl(str(tmp_path / "s.stl"), v, f)
    v2, f2 = print_file.read_stl(tmp_path / "s.stl")
    assert len(f2) == len(f) and len(v2) == len(v)
    assert mesh.is_watertight(f2) and mesh.volume(v2, f2) == pytest.approx(mesh.volume(v, f), rel=1e-4)


def test_packed_file_carries_the_paint_and_the_settings(built, tmp_path):
    v, f = built
    m = print_file.seam_faces(v, f)
    out = tmp_path / "shade_print.3mf"
    settings = tmp_path / "project_settings.config"
    settings.write_text(json.dumps({"seam_position": "aligned"}))
    print_file.pack(out, v, f, m, settings, bed=(0, 256, 0, 256))
    z = zipfile.ZipFile(out)
    model = z.read("3D/Objects/object_1.model").decode()
    assert model.count("<triangle ") == len(f)
    assert model.count('paint_seam="4"') == int(m.sum())       # 4: seam enforcer, whole triangle
    assert json.loads(z.read("Metadata/project_settings.config"))["seam_position"] == "aligned"
    item = re.search(r'<item [^>]*transform="([^"]+)"', z.read("3D/3dmodel.model").decode()).group(1)
    tx, ty, tz = (float(n) for n in item.split()[9:])
    assert (tx, ty) == pytest.approx((128, 128), abs=0.1) and tz == pytest.approx(0, abs=1e-3)


@pytest.mark.parametrize("nozzle, line_w", [("0.4", 0.42), ("0.2", 0.22)])
def test_process_overrides(nozzle, line_w):
    setup = print_file.SETUPS[nozzle]
    s = setup["process_set"]
    assert nozzle in setup["machine"]
    assert s["seam_position"] == "aligned" and s["enable_support"] == "0"
    assert s["brim_type"] == "outer_only"
    # walls only: enough loops from each side to fill the thickest wall
    assert 2 * int(s["wall_loops"]) * line_w >= layout.Params().t_max


def test_the_default_nozzle_is_the_one_the_tone_tests_were_printed_with():
    assert print_file.NOZZLE == "0.4"


def test_seam_starts_reads_where_each_outer_wall_begins():
    g = """; CHANGE_LAYER
; Z_HEIGHT: 0.1
G1 X10 Y20 Z.5
G1 Z.1
; FEATURE: Outer wall
G1 X11 Y20 E.1
G1 X12 Y21 E.1
; FEATURE: Inner wall
G1 X50 Y50 E.1
; CHANGE_LAYER
; Z_HEIGHT: 0.2
G1 X30.5 Y-4 F60000
; FEATURE: Outer wall
G1 X31 Y-4 E.1
"""
    assert print_file.seam_starts(g).tolist() == [[0.1, 10, 20], [0.2, 30.5, -4]]


def test_seam_starts_ignores_a_wall_that_carries_on_after_an_overhang_stretch():
    # Bambu Studio relabels part of a loop "Overhang wall" and then "Outer wall" again: not a new start.
    g = """; Z_HEIGHT: 0.3
G1 X1 Y1 F60000
G1 E.8 F1800
; FEATURE: Outer wall
G1 X2 Y1 E.1
; FEATURE: Overhang wall
G1 X3 Y1 E.1
; FEATURE: Outer wall
G1 X4 Y1 E.1
"""
    assert print_file.seam_starts(g).tolist() == [[0.3, 1, 1]]


def test_seam_starts_counts_an_outer_wall_that_follows_an_inner_wall_without_a_travel():
    g = """; Z_HEIGHT: 0.3
G1 X1 Y1 F60000
; FEATURE: Inner wall
G1 X2 Y1 E.1
; FEATURE: Outer wall
G1 X3 Y1 E.1
"""
    assert print_file.seam_starts(g).tolist() == [[0.3, 2, 1]]


def test_seam_starts_counts_a_second_loop_under_the_same_feature_label():
    # Outside and bore loops can share one "Outer wall" label, with only a travel between them.
    g = """; Z_HEIGHT: 0.3
G1 X1 Y1 F60000
; FEATURE: Outer wall
G1 X2 Y1 E.1
G1 X2.1 Y1 E-.2
G1 X9 Y9 F60000
G1 X10 Y9 E.1
"""
    assert print_file.seam_starts(g).tolist() == [[0.3, 1, 1], [0.3, 9, 9]]


def _box(w, d, h, x0=0.0):
    v = np.array([[x0 + x, y, z] for x in (0, w) for y in (0, d) for z in (0, h)], dtype=float)
    f = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1],
                  [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]])
    return v, f


def test_a_plate_of_several_parts_sits_them_side_by_side_centred_and_unpainted(tmp_path):
    settings = tmp_path / "s.config"
    settings.write_text("{}")
    out = tmp_path / "plate.3mf"
    parts = [("a", *_box(40, 20, 5, x0=7), None), ("b", *_box(20, 30, 8), None)]
    print_file.pack_plate(out, parts, settings, bed=(0, 256, 0, 256))
    z = zipfile.ZipFile(out)
    model = z.read("3D/Objects/object_1.model").decode()
    assert model.count("<object ") == 2 and "paint_seam" not in model
    items = re.findall(r'<item [^>]*transform="([^"]+)"', z.read("3D/3dmodel.model").decode())
    (ax, ay, _), (bx, by, _) = ([float(n) for n in t.split()[9:]] for t in items)
    a0, a1, b0, b1 = ax + 7, ax + 47, bx, bx + 20            # each part's extent in x on the bed
    assert b0 - a1 == pytest.approx(10)                       # 10 mm apart
    assert (a0 + b1) / 2 == pytest.approx(128)                # the group is centred
    assert ay + 10 == pytest.approx(128) and by + 15 == pytest.approx(128)
    cfg = z.read("Metadata/model_settings.config").decode()
    assert cfg.count("<model_instance>") == 2 and 'value="a"' in cfg and 'value="b"' in cfg


def test_a_plate_too_wide_for_the_bed_is_refused(tmp_path):
    settings = tmp_path / "s.config"
    settings.write_text("{}")
    with pytest.raises(SystemExit):
        print_file.pack_plate(tmp_path / "x.3mf", [("a", *_box(200, 20, 5), None), ("b", *_box(60, 20, 5), None)],
                              settings, bed=(0, 256, 0, 256))


def test_the_base_setup_is_wood_pla_on_the_04_nozzle_without_supports():
    u = print_file.SETUPS["base"]
    assert "0.4" in u["machine"] and "Wood" in u["filament"]
    assert u["process_set"]["enable_support"] == "0" and u["process_set"]["seam_position"] == "aligned"


def test_seam_paint_can_go_up_the_back_instead():
    v, f = print_file.read_stl("lamp_base.stl")
    m = print_file.seam_faces(v, f, end="+y")
    c = v[f[m]].mean(axis=1)
    assert m.any() and np.abs(c[:, 0]).max() <= print_file.SEAM_HALF_W and c[:, 1].min() > 0
    assert c[:, 1].max() > v[:, 1].max() - 1 and c[:, 2].max() > v[:, 2].max() - 3   # the outer wall, to the top


def test_the_base_setup_slows_the_outer_wall_and_scarfs_its_seam():
    u = print_file.SETUPS["base"]
    # in the process settings, not the filament's: Bambu Studio reloads filament presets from the AMS
    s = u["process_set"]
    assert s["override_filament_scarf_seam_setting"] == "1" and s["seam_slope_type"] == "external"
    assert "filament_set" not in u
    assert int(u["process_set"]["outer_wall_speed"]) <= 60 and u["seam_end"] == "+y"
    assert print_file.SETUPS["0.4"]["seam_end"] == "+x"
