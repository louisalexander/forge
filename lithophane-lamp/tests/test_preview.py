import numpy as np
from PIL import Image
import layout, preview, standin

P = layout.Params(pitch=1.0)
img, mask = standin.picture()
T = layout.thickness_map(P, img, mask)

def test_sizes():
    assert preview.unrolled(P, T).size == (round(P.outline.length * 4), 130 * 4)
    assert preview.front(P, T).size == (150 * 4, 130 * 4)

def test_thin_is_bright_and_warm():
    a = np.asarray(preview.unrolled(P, T)).astype(float)
    collar = a[-20:, :, :].mean(); photo = a[100:400, 500:880, :].mean()
    assert photo > 2 * collar
    assert a[..., 0].mean() > a[..., 1].mean() > a[..., 2].mean()

def test_front_view_is_not_mirrored():
    t = np.full_like(T, 2.8); z, s = layout.grid(P)
    t[:, (s > 30) & (s < 40)] = 0.6                       # a bright stripe right of centre
    a = np.asarray(preview.front(P, t)).astype(float).sum(axis=(0, 2))
    assert 400 < np.argmax(a) < 480                       # x = 30..40 mm right of centre, at 4 px per mm

def test_front_view_is_upright():
    t = np.full_like(T, 2.8); z, s = layout.grid(P)
    t[z > 100] = 0.6                                      # bright near the top of the shade
    a = np.asarray(preview.front(P, t)).astype(float).sum(axis=(1, 2))
    assert a[:100].mean() > 2 * a[200:].mean()            # image row 0 is the top

def test_back_view_shows_the_back_caption_and_not_the_photo():
    grey = Image.new("RGB", (300, 200), (128, 128, 128))
    p = layout.Params(back_text="Summer 2025")
    plain = np.asarray(preview.back(P, layout.thickness_map(P, grey)).convert("L")).astype(int)
    cap = np.asarray(preview.back(p, layout.thickness_map(p, grey)).convert("L")).astype(int)
    diff = np.abs(cap - plain) > 20
    ys, xs = np.where(diff)
    assert diff.any() and ys.min() > cap.shape[0] * 0.7              # only low down, in the band
    assert abs((xs.min() + xs.max()) / 2 - cap.shape[1] / 2) < 8     # centred on the back face

def test_sheet_has_front_back_and_unrolled():
    t = layout.thickness_map(P, Image.new("RGB", (300, 200), (128, 128, 128)))
    a, b, c = preview.front(P, t), preview.back(P, t), preview.unrolled(P, t)
    assert preview.sheet(P, t).width == a.width + b.width + c.width + 4 * 10 * preview.PX_PER_MM
