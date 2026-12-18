import numpy as np, pytest
from PIL import Image
import tone

def test_thickness_endpoints_and_midpoint():
    t = tone.thickness(np.array([1.0, 0.0, 0.5]), 0.6, 2.8, 1.0)
    assert t == pytest.approx([0.6, 2.8, 1.4357], abs=0.002)

def test_thickness_is_monotone():
    t = tone.thickness(np.linspace(0, 1, 101), 0.6, 2.8, 1.0)
    assert np.all(np.diff(t) < 0)

def test_perceived_brightness_is_linear():
    b = np.linspace(0, 1, 11)
    lum = tone.transmission(tone.thickness(b, 0.6, 2.8, 1.0), 1.0) ** (1 / 2.2)
    assert np.allclose(np.diff(lum), np.diff(lum)[0], atol=1e-6)

def _split(w, h):                     # left half black, right half white
    a = np.zeros((h, w, 3), np.uint8); a[:, w // 2:] = 255
    return Image.fromarray(a)

def test_cover_crop_never_stretches():
    out = tone.prepare(_split(400, 100), (100, 100), bg_soften=0, sky_pull=0, local_contrast=0)
    assert out.shape == (100, 100)
    assert out[:, :45].max() < 0.05 and out[:, 55:].min() > 0.95   # centre kept, edge still in the middle

def test_crop_fractions():
    out = tone.prepare(_split(400, 100), (50, 50), crop=(0.5, 0, 1, 1), bg_soften=0, sky_pull=0, local_contrast=0)
    assert out.min() > 0.95

def test_exif_rotation(tmp_path):
    img = _split(40, 20); exif = Image.Exif(); exif[0x0112] = 6       # rotate 90 clockwise to view
    p = tmp_path / "r.jpg"; img.save(p, exif=exif)
    assert tone.load_photo(str(p)).size == (20, 40)

@pytest.mark.parametrize("mode", ["RGBA", "L", "CMYK", "I;16"])
def test_modes_are_converted(tmp_path, mode):
    p = tmp_path / ("m.tif"); Image.new(mode, (30, 20)).save(p)
    assert tone.load_photo(str(p)).mode == "RGB"

def test_unreadable_file_says_export_jpeg(tmp_path):
    p = tmp_path / "x.heic"; p.write_bytes(b"not an image")
    with pytest.raises(ValueError, match="JPEG"): tone.load_photo(str(p))

def test_mask_softens_background_only():
    rng = np.random.default_rng(1)
    img = Image.fromarray(rng.integers(0, 255, (100, 100, 3), dtype=np.uint8))
    mask = Image.new("L", (37, 23), 0); mask.paste(255, (0, 0, 18, 23))     # left half is people, odd size
    a = tone.prepare(img, (100, 100), mask=mask, bg_soften=1, sky_pull=0, local_contrast=0)
    assert a[:, 60:].std() < 0.5 * a[:, :40].std()
    assert a[:, 60:].mean() > a[:, :40].mean()                              # background lightened

def test_no_mask_is_fine():
    assert tone.prepare(_split(100, 100), (50, 50)).shape == (50, 50)

def _step():                          # left 0.3, right 0.7
    a = np.full((60, 120, 3), 77, np.uint8); a[:, 60:] = 179
    return Image.fromarray(a)

def test_sharpen_overshoots_at_an_edge_and_leaves_flat_areas():
    kw = dict(bg_soften=0, sky_pull=0, local_contrast=0)
    plain = tone.prepare(_step(), (120, 60), **kw)
    sharp = tone.prepare(_step(), (120, 60), sharpen=1.0, sharpen_px=3, **kw)
    assert sharp[30, 61] > plain[30, 61] + 0.05 and sharp[30, 58] < plain[30, 58] - 0.05
    assert sharp[30, 10] == pytest.approx(plain[30, 10], abs=0.01)
    assert sharp[30, 110] == pytest.approx(plain[30, 110], abs=0.01)

def _half_mask(w, h):                 # people on the left half
    a = np.zeros((h, w), np.uint8); a[:, : w // 2] = 255
    return Image.fromarray(a)

def test_bg_plain_replaces_the_background_and_keeps_the_people():
    noise = Image.fromarray(np.random.default_rng(0).integers(0, 255, (60, 120, 3), dtype=np.uint8))
    kw = dict(mask=_half_mask(120, 60), bg_soften=0, sky_pull=0, local_contrast=0)
    keep = tone.prepare(noise, (120, 60), **kw)
    out = tone.prepare(noise, (120, 60), bg_plain=1.0, bg_level=0.6, **kw)
    assert np.allclose(out[:, 70:], 0.6, atol=0.01)
    assert np.allclose(out[:, :50], keep[:, :50], atol=0.01)

def test_brightness_of_undoes_thickness():
    b = np.array([0.1, 0.5, 0.9])
    assert tone.brightness_of(tone.thickness(b, 0.6, 2.8, 1.0), 0.6, 2.8, 1.0) == pytest.approx(b)
