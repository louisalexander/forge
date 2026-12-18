#!/usr/bin/env python3
"""Build the lamp shade from a photo: `litho.py shade --photo photo/family.jpg -o out/shade.stl`."""
import argparse
import dataclasses
import os
import sys

from PIL import Image

import layout
import mesh
import preview
import standin
import tone


def _floats(n):
    def parse(text):
        vals = [float(x) for x in text.split(",")]
        if len(vals) != n:
            raise argparse.ArgumentTypeError(f"expected {n} comma-separated numbers, got {text!r}")
        return tuple(vals)
    return parse


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sh = sub.add_parser("shade", help="write the shade (or a test piece of it) as STL")
    sh.add_argument("-o", "--out", help="STL to write")
    sh.add_argument("--preview", metavar="PNG", help="write a simulated lit picture: front view and unrolled wall")
    src = sh.add_mutually_exclusive_group(required=True)
    src.add_argument("--photo", help="the photo (JPEG or PNG)")
    src.add_argument("--standin", action="store_true", help="use the drawn stand-in picture")
    sh.add_argument("--mask", help="people mask PNG, white on the people (see `make mask`)")
    sh.add_argument("--crop", type=_floats(4), metavar="L,T,R,B", help="part of the photo to use, as fractions")
    sh.add_argument("--tone-test", type=_floats(4), metavar="S0,S1,Z0,Z1",
                    help="write only this piece of the shade (mm along the face, mm up)")
    for f in dataclasses.fields(layout.Params):
        kind = float if f.default is None else type(f.default)
        sh.add_argument("--" + f.name.replace("_", "-"), type=kind, default=f.default,
                        help="default: follows the shade" if f.default is None else f"default {f.default!r}")
    a = ap.parse_args(argv)
    if not (a.out or a.preview):
        ap.error("nothing to do: give -o and/or --preview")

    p = layout.Params(**{f.name: getattr(a, f.name) for f in dataclasses.fields(layout.Params)})
    try:
        if a.standin:
            img, mask = standin.picture()
        else:
            img = tone.load_photo(a.photo)
            mask = Image.open(a.mask) if a.mask else None
        t = layout.thickness_map(p, img, mask, crop=a.crop)
    except (ValueError, OSError) as e:
        sys.exit(f"litho.py: {e}")
    if a.preview:
        os.makedirs(os.path.dirname(os.path.abspath(a.preview)), exist_ok=True)
        preview.sheet(p, t).save(a.preview)
        print(a.preview)
    if not a.out:
        return
    if a.tone_test:
        s0, s1, z0, z1 = a.tone_test
        v, f = mesh.shade(p, t, s_range=(s0, s1), z_range=(z0, z1))
    else:
        v, f = mesh.shade(p, t)
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    mesh.write_stl(a.out, v, f)
    print(f"{a.out}: {len(f)} triangles, {mesh.volume(v, f) / 1000:.1f} cm3")


if __name__ == "__main__":
    main()
