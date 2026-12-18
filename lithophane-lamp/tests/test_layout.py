import numpy as np, pytest
from PIL import Image
import layout, standin

P = layout.Params()

def test_grid():
    z, s = layout.grid(P)
    assert len(z) == 521 and z[0] == 0 and z[-1] == 130
    assert len(s) == 1381 and s[len(s) // 2] == 0

def test_zones_fill_the_height():
    zs = list(layout.zones(P).values())
    assert zs[0][0] == 0 and zs[-1][1] == 130
    assert all(a[1] == b[0] for a, b in zip(zs, zs[1:]))
    assert layout.zones(P)["photo"] == (29, 125)

@pytest.fixture(scope="module")
def tmap():
    img, mask = standin.picture()
    return layout.thickness_map(P, img, mask)

def test_bounds_and_solid_bands(tmap):
    z, s = layout.grid(P)
    assert tmap.shape == (521, 1381)
    assert tmap.min() >= 0.6 - 1e-6 and tmap.max() <= 2.8 + 1e-6
    assert np.allclose(tmap[z <= 8], 2.8) and np.allclose(tmap[z >= 127], 2.8)

def test_back_is_plain(tmap):
    z, s = layout.grid(P)
    back = np.abs(s) > 90
    mid = (z > 12) & (z < 124)
    assert np.allclose(tmap[np.ix_(mid, back)], 1.2)

def test_photo_feathers_into_plain_wall(tmap):
    z, s = layout.grid(P)
    row = tmap[np.argmin(np.abs(z - 77))]
    edge = np.abs(np.abs(s) - 75) < 1.0
    assert np.allclose(row[edge], 1.2, atol=0.05)
    seam = np.abs(np.abs(s) - 75) < 6                       # where picture meets plain wall: no cliff
    assert np.abs(np.diff(row))[seam[1:]].max() < 0.1

def test_picture_is_not_mirrored():
    a = np.zeros((300, 400, 3), np.uint8); a[40:80, 300:360] = 255        # bright patch, upper right
    t = layout.thickness_map(layout.Params(falloff_comp=0), Image.fromarray(a))
    z, s = layout.grid(P)
    i, j = np.unravel_index(np.argmin(np.where((z[:, None] > 29) & (z[:, None] < 125), t, 9)), t.shape)
    assert s[j] > 20 and z[i] > 90

def test_name_letters_are_bright_on_dark(tmap):
    z, s = layout.grid(P)
    band = tmap[np.ix_((z > 11) & (z < 25), np.abs(s) < 60)]
    assert band.min() == pytest.approx(0.6, abs=0.05) and band.max() == pytest.approx(2.2, abs=0.05)

def test_long_name_shrinks_then_refuses():
    cols, rows = 600, 64
    assert layout.name_mask(layout.Params(name="Featherstonehaugh"), cols, rows).any()
    with pytest.raises(ValueError, match="1.2 mm"):
        layout.name_mask(layout.Params(name="A" * 80), cols, rows)

def test_name_fits_inside_the_band_width():
    m = layout.name_mask(layout.Params(name="Featherstonehaugh"), 600, 64)
    xs = np.where(m.any(axis=0))[0]
    assert xs.min() >= 30 and xs.max() <= 570                # 90 % of the width, centred

def test_light_is_a_disc_in_the_base_brightest_low_on_a_face():
    g = layout.falloff(P); z, s = layout.grid(P)
    i, j = np.unravel_index(np.argmax(g), g.shape)
    assert abs(s[j]) < 1 or abs(abs(s[j]) - P.outline.length / 2) < 1
    assert P.light_z < z[i] < P.light_z + 40 and g.max() == pytest.approx(1)
    front = g[:, len(s) // 2]
    assert front[np.argmin(np.abs(z - 120))] < front[np.argmin(np.abs(z - 50))]

def test_bounced_light_keeps_the_top_of_the_shade_lit():
    assert layout.falloff(P).min() >= P.bounce / (1 + P.bounce) - 1e-9
    assert layout.falloff(layout.Params(bounce=0)).min() < 0.05


def test_default_name_font_is_baskerville_semibold():
    assert layout._font(layout.Params(), 40).getname() == ("Baskerville", "SemiBold")


def test_font_style_picks_a_face_out_of_a_collection():
    p = layout.Params(font="/System/Library/Fonts/Supplemental/Baskerville.ttc", font_style="Bold Italic")
    assert layout._font(p, 40).getname() == ("Baskerville", "Bold Italic")


def test_unknown_font_style_names_the_ones_there_are():
    p = layout.Params(font="/System/Library/Fonts/Supplemental/Baskerville.ttc", font_style="Chunky")
    with pytest.raises(ValueError, match="SemiBold"):
        layout._font(p, 40)

def _back_block(p, t):
    z, s = layout.grid(p)
    z0, z1 = layout.zones(p)["name"]
    rows = np.where((z >= z0) & (z <= z1))[0]
    return rows, layout.back_columns(p), t[np.ix_(rows, layout.back_columns(p))]

GREY = Image.new("RGB", (300, 200), (128, 128, 128))

def test_back_is_plain_without_back_text():
    _, _, block = _back_block(P, layout.thickness_map(P, GREY))
    assert np.allclose(block, P.t_plain)

def test_back_text_reads_left_to_right_from_behind():
    p = layout.Params(back_text="Summer 2025")
    rows, cols, block = _back_block(p, layout.thickness_map(p, GREY))
    want = layout.text_mask(p, p.back_text, len(cols), len(rows))[::-1]
    inner = (slice(16, -16), slice(40, -40))                 # clear of the feathered edges
    assert ((block < (p.t_min + p.t_band) / 2) == want)[inner].mean() > 0.97
    assert want[inner].any() and block.min() == pytest.approx(p.t_min, abs=0.05)

def test_back_text_leaves_the_front_alone():
    a = layout.thickness_map(P, GREY)
    b = layout.thickness_map(layout.Params(back_text="Summer 2025"), GREY)
    z, s = layout.grid(P)
    assert np.array_equal(a[:, np.abs(s) <= P.photo_w / 2], b[:, np.abs(s) <= P.photo_w / 2])

def test_back_columns_run_on_across_the_seam_of_the_map():
    z, s = layout.grid(P)
    c = layout.back_columns(P)
    step = np.diff(s[c]) % P.outline.length
    assert np.allclose(step, P.outline.length / len(s)) and len(c) == pytest.approx(P.back_w / P.pitch, abs=2)

def test_t_dark_caps_the_picture_but_not_the_collar():
    p = layout.Params(t_dark=2.0, sharpen=0)
    t = layout.thickness_map(p, Image.new("RGB", (300, 200), (0, 0, 0)))
    z, s = layout.grid(p)
    z0, z1 = layout.zones(p)["photo"]
    pic = t[np.ix_((z > z0 + 4) & (z < z1 - 8), np.abs(s) < 40)]
    assert pic.max() == pytest.approx(2.0, abs=1e-3) and t[0].max() == pytest.approx(p.t_max)
    assert layout.Params().t_dark == layout.Params().t_max

def test_t_dark_must_lie_between_the_thinnest_and_thickest_wall():
    with pytest.raises(ValueError):
        layout.Params(t_dark=3.5)
    with pytest.raises(ValueError):
        layout.Params(t_dark=0.5)

def test_plain_background_matches_the_plain_wall():
    p = layout.Params(bg_plain=1.0, falloff_comp=0, sharpen=0, sky_pull=0, local_contrast=0)
    nothing = Image.new("L", (300, 200), 0)                   # a mask with nobody in it
    noise = Image.fromarray(np.random.default_rng(0).integers(0, 255, (200, 300, 3), dtype=np.uint8))
    t = layout.thickness_map(p, noise, nothing)
    z, s = layout.grid(p)
    z0, z1 = layout.zones(p)["photo"]
    assert np.allclose(t[np.ix_((z > z0) & (z < z1 - 8), np.abs(s) < 70)], p.t_plain, atol=0.02)

def test_defaults_are_the_settings_the_tone_test_proved():
    p = layout.Params()
    assert (p.relief, p.sharpen, p.t_min, p.t_dark) == ("outside", 0.0, 0.6, 2.8)
